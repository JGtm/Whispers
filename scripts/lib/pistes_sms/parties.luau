--!nonstrict
-- Ce que le mod range dans chaque sauvegarde de l'histoire, pour que les pistes suivent la partie chargee : une
-- ancienne sauvegarde retrouve ses trouvailles d'alors, une nouvelle partie repart de zero.
-- VISE garde ce bloc a cote des donnees du jeu, sans y toucher (vise.gameui.save_get et save_set).
local Rangs = require("pistes_sms/rangs")

local M = {}

M.MAX = 4096 -- octets acceptes par VISE
local ENTETE = "PSMS1" -- que lisent aussi les versions d'avant la 0.22.0
local PLEIN = "PSMS2" -- meme bloc, avec les bits de rangs.luau : presque tout trouve, les codes ne tiendraient pas
local AUTEURS = { jason = "j", lucia = "l", j = "jason", l = "lucia" }
local DRAPEAUX = { "b", "t", "f", "m", "v", "d", "c", "y", "s", "e", "j" } -- en ajouter seulement a la fin : les anciens blocs restent lisibles

local function somme(texte: string): string -- Adler-32
    local a, b = 1, 0
    for i = 1, #texte do
        a = (a + string.byte(texte, i)) % 65521
        b = (b + a) % 65521
    end
    return string.pack(">I2I2", b, a)
end

local function hexa(code: string): number?
    return if string.find(code, "^%x%x%x%x%x%x$") then tonumber(code, 16) else nil
end

-- Des numeros de 24 bits, ranges : on note l'ecart avec le precedent, en code de Rice (le quotient en unaire, puis `k`
-- bits). Noter celles qui restent serait plus court, mais une piste ajoutee plus tard passerait alors pour
-- trouvee.
local function serrer(liste: { number }): string
    table.sort(liste)
    local k = 0
    while k < 24 and 2 ^ (k + 1) * math.max(1, #liste) < 2 ^ 24 * 0.7 do
        k += 1
    end
    local tampon, bit, avant = buffer.create(#liste * 4 + 80), 0, 0
    for _, n in liste do
        local ecart = n - avant
        local quotient = ecart // 2 ^ k
        avant = n
        for _ = 1, quotient do
            buffer.writebits(tampon, bit, 1, 1)
            bit += 1
        end
        buffer.writebits(tampon, bit + 1, k, ecart % 2 ^ k) -- le zero qui finit l'unaire est deja la
        bit += 1 + k
    end
    return string.pack(">I2I1", #liste, k) .. buffer.readstring(tampon, 0, math.ceil(bit / 8))
end

local function desserrer(texte: string): { number }?
    if #texte < 3 then
        return nil
    end
    local combien, k = string.unpack(">I2I1", texte)
    local tampon, fin, bit, n, liste = buffer.fromstring(texte), #texte * 8, 24, 0, {}
    for _ = 1, combien do
        while bit < fin and buffer.readbits(tampon, bit, 1) == 1 do
            n += 2 ^ k
            bit += 1
        end
        if k > 24 or bit + 1 + k > fin then
            return nil
        end
        n += buffer.readbits(tampon, bit + 1, k)
        bit += 1 + k
        table.insert(liste, n)
    end
    return liste
end

-- e : etat du mod ; heure : tout message plus recent sera oublie au chargement ; temoin : ce que le jeu avait compte
-- alors. Si tout ne tient pas, des zones ouvertes s'en vont, jamais une trouvaille.
function M.coder(e, heure: number, temoin: number): string?
    local numeros, mots = {}, {}
    local cases, codes = Rangs.ranger(e.trouvees)
    for _, code in codes do
        local n = hexa(code)
        if n then
            table.insert(numeros, n)
        else
            table.insert(mots, code) -- les rumeurs ont un nom, pas un numero
        end
    end
    table.sort(mots)
    local actives, bilans = {}, {}
    for _, a in e.actives do
        local bits = 0
        for i, nom in DRAPEAUX do
            bits += if a[nom] then 2 ^ (i - 1) else 0
        end
        table.insert(actives, table.concat({ a.p, a.n, bits, a.k or "", a.i or "", AUTEURS[a.q or ""] or "" }, ","))
    end
    for genre, b in e.bilans do
        table.insert(bilans, table.concat({ genre, b.n, b.p or "" }, ","))
    end
    table.sort(bilans)
    local tete = `{math.ceil(heure)},{temoin},{e.partie or 0}\n`
    local suite = "\n" .. table.concat(bilans, ";") .. "\n" .. table.concat(mots, ",") .. "\n"
        .. (if cases then string.pack(">s2", cases) else "") .. serrer(numeros)
    local zones = table.concat(actives, ";")
    while #ENTETE + 4 + #tete + #zones + #suite > M.MAX do
        if #actives == 0 then
            return nil
        end
        table.remove(actives)
        zones = table.concat(actives, ";")
    end
    local corps = tete .. zones .. suite
    return (if cases then PLEIN else ENTETE) .. somme(corps) .. corps
end

-- L'inverse ; connus : code -> piste. Un bloc abime, ou d'une autre version, rend nil : rien n'est applique a moitie.
function M.lire(bloc: any, connus)
    if type(bloc) ~= "string" or #bloc > M.MAX or #bloc < #ENTETE + 4 then
        return nil
    end
    local plein = string.sub(bloc, 1, #ENTETE) == PLEIN
    if not plein and string.sub(bloc, 1, #ENTETE) ~= ENTETE then
        return nil
    end
    local corps = string.sub(bloc, #ENTETE + 5)
    if string.sub(bloc, #ENTETE + 1, #ENTETE + 4) ~= somme(corps) then
        return nil
    end
    local entete, actives, bilans, mots, serres = string.match(corps, "^([^\n]*)\n([^\n]*)\n([^\n]*)\n([^\n]*)\n(.*)$")
    local heure, temoin, partie = string.match(entete or "", "^(%d+),(%d+),(%d+)$")
    local cases = ""
    if heure and plein then
        cases = string.unpack(">s2", serres) -- la somme est juste : le texte est entier
        serres = string.sub(serres, #cases + 3)
    end
    local numeros = if heure then desserrer(serres) else nil
    if not numeros then
        return nil
    end
    local d = { heure = tonumber(heure), temoin = tonumber(temoin), partie = tonumber(partie), trouvees = {}, actives = {}, bilans = {} }
    for _, n in numeros do
        d.trouvees[string.format("%06x", n)] = true
    end
    if plein then
        Rangs.relire(cases, d.trouvees)
    end
    for code in string.gmatch(mots, "[^,]+") do
        d.trouvees[code] = true
    end
    for texte in string.gmatch(actives, "[^;]+") do
        local p, n, bits, k, i, q = string.match(texte, "^(%w+),(%d+),(%d+),(%d*),(%d*),([jl]?)$")
        local piste = connus[p or ""]
        if piste then -- une piste disparue du mod s'en va sans bruit
            local a = { p = p, g = piste.genre, n = math.clamp(tonumber(n) :: number, 0, 2), k = tonumber(k), i = tonumber(i), q = AUTEURS[q] }
            for rang, nom in DRAPEAUX do
                a[nom] = math.floor(tonumber(bits) :: number / 2 ^ (rang - 1)) % 2 == 1
            end
            table.insert(d.actives, a)
        end
    end
    for texte in string.gmatch(bilans, "[^;]+") do
        local genre, n, p = string.match(texte, "^(%w+),(%d+),(%d*)$")
        if genre then
            d.bilans[genre] = { n = tonumber(n), p = tonumber(p) }
        end
    end
    return d
end

-- ---------------------------------------------------------------- suivi

-- VISE ne signale pas qu'une sauvegarde est rechargee dans la minute, sauf si l'on a ecrit entre-temps. On ecrit donc vite,
-- meme sans rien de neuf, en laissant passer la double lecture d'un chargement.
local ATTENTE = 5 -- secondes
local PATIENCE = 30 -- secondes laissees au jeu pour passer a l'ecran noir apres une lecture
local RETARD = 2 -- le jeu sauvegarde souvent juste apres un ramassage, avant que le bloc soit a jour
local CONFIRME = 5 -- lectures de suite avant de croire que le jeu a recule
local ETEINT = "PSMS0" -- laisse a la place du bloc quand le joueur coupe le suivi : VISE ne sait pas l'enlever
local SECOURS = 3 -- listes gardees dans la memoire du mod avant chaque remplacement

local Suivi = {}
Suivi.__index = Suivi

-- coeur.partie : lire() -> chargement, bloc | nil, raison | nil ; ecrire(chargement, bloc) -> boolean
-- coeur.monde.entrees() : fois ou la partie est revenue a l'ecran.
-- coeur.monde.temoin(familles) : objets comptes par le jeu, plus un si le prologue est fini ; nil sans reponse.
function M.suivre(coeur)
    local familles, vues = {}, {}
    for _, reglage in coeur.genres do
        for _, f in if reglage.hors_temoin then {} else reglage.compteurs or {} do
            if not vues[f] then
                vues[f] = true
                table.insert(familles, f)
            end
        end
    end
    return setmetatable({ coeur = coeur, familles = familles, chargement = nil, muette = false, temoin = 0, baisse = 0,
        libre = 0, a_ecrire = true, signale = {} }, Suivi)
end

function Suivi:noter(cle: string, texte: string)
    if not self.signale[cle] then
        self.signale[cle] = true
        self.coeur.journal(texte)
    end
end

-- Une liste remplacee reste dans la memoire du mod : si une sauvegarde etait mal reconnue, rien ne serait perdu.
-- Rend faux si elle n'a pas pu y etre rangee.
function Suivi:mettre_de_cote(raison: string): boolean
    local c = self.coeur
    if next(c.etat.trouvees) == nil and #c.etat.actives == 0 then
        return true
    end
    local bloc = M.coder(c.etat, c.maintenant(), self.temoin)
    local anciennes = c.lire("secours")
    local liste = if type(anciennes) == "table" then table.clone(anciennes) else {}
    if not bloc then
        return false
    else
        table.insert(liste, { h = c.maintenant(), raison = raison, bloc = (string.gsub(bloc, ".", function(o)
            return string.format("%02x", string.byte(o))
        end)) })
        while #liste > SECOURS do
            table.remove(liste, 1)
        end
        return c.ecrire("secours", liste) == true or c.ecrire("secours", { liste[#liste] }) == true
    end
end

local function compter(t): number
    local n = 0
    for _ in t do
        n += 1
    end
    return n
end

local function pareil(c, d): boolean
    local etat = c.etat
    if compter(etat.trouvees) ~= compter(d.trouvees) or #etat.actives ~= #d.actives then
        return false
    end
    for code in d.trouvees do
        if not etat.trouvees[code] then
            return false
        end
    end
    for genre, messages in etat.conversations do -- une nouvelle partie n'a encore parle a personne, sauf a The Host
        if d.heure == 0 and not c:est_hote(genre) and #messages > 0 then
            return false
        end
    end
    for _, a in d.actives do
        local connue = false
        for _, b in etat.actives do
            connue = connue or a.p == b.p
        end
        if not connue then
            return false
        end
    end
    return true
end

function Suivi:appliquer(d, raison: string)
    local c = self.coeur
    c:reunir(d.trouvees) -- un bloc d'avant la reunion ne doit pas passer pour une autre partie
    if pareil(c, d) then
        c.journal(`partie : {raison}, rien a changer`)
        return
    end
    if not self:mettre_de_cote(raison) then -- plus de place : ne rien perdre, et ne rien ecrire dans cette partie
        self.muette = true
        c.journal(`partie : {raison}, mais la liste actuelle n'a pas pu etre mise de cote ; elle reste`)
        return
    end
    c.journal(`partie : {raison}, {compter(c.etat.trouvees)} trouvees avant, {compter(d.trouvees)} maintenant`)
    c:remplacer(d)
    self.a_ecrire = true
end

-- Une sauvegarde d'avant ce suivi n'a pas de bloc : on garde la liste, sauf ce que le jeu dit ne pas avoir ete pris.
function Suivi:confronter()
    local c, trouvees, retirees = self.coeur, {}, 0
    for code in c.etat.trouvees do
        local p = c.par_code[code]
        if p and p.o and c.monde.trouvee(p) == false then
            retirees += 1
        else
            trouvees[code] = true
        end
    end
    if retirees > 0 then
        self:appliquer({ heure = math.huge, trouvees = trouvees, actives = c.etat.actives, bilans = c.etat.bilans, partie = c.etat.partie },
            `sauvegarde sans bloc, {retirees} trouvailles que le jeu dement`)
    end
end

function Suivi:charger(chargement: number, bloc: string?, raison: string?)
    local c = self.coeur
    self.chargement, self.baisse, self.libre = chargement, 0, c.horloge + ATTENTE
    self.muette, self.a_ecrire = raison == "not_read", true
    c.comptes, c.prises, c.surprise = {}, {}, nil -- les compteurs d'une autre partie ne prouvent rien dans celle-ci
    self.temoin = c.etat.temoin or 0
    if self.muette then
        c.journal("partie : le bloc n'a pas pu etre lu, rien ne sera ecrit avant le prochain chargement")
        return
    end
    local d = if bloc then M.lire(bloc, c.par_code) else nil
    if d then
        self.temoin = d.temoin
        self:appliquer(d, "sauvegarde reconnue")
    else
        c.journal(if bloc then "partie : bloc illisible, la progression actuelle est gardee"
            else "partie : sauvegarde sans bloc, la progression actuelle est gardee")
        self:confronter()
    end
end

-- Le jeu lit la sauvegarde pendant que l'ancien monde est encore la. Tant que le nouveau n'est pas affiche, rien de ce
-- que dit le jeu ne vaut pour la partie qui arrive. Rend vrai pendant cette attente.
function Suivi:attendre(chargement: number): boolean
    local c = self.coeur
    if self.chargement == nil or not c.monde.entrees then
        return false
    elseif self.attendu ~= chargement then
        self.attendu, self.limite = chargement, c.horloge + PATIENCE
    end
    return c.monde.entrees() == self.depart and c.horloge < self.limite
end

-- Lue, mais jamais chargee : aucun ecran noir, ou un ecran noir (mort, mission) qui a laisse la meme partie en place.
function Suivi:pas_chargee(chargement: number, bloc: string?): boolean
    local c = self.coeur
    if self.attendu ~= chargement then
        return false
    elseif c.monde.entrees() == self.depart then
        return true
    end
    local d = if bloc then M.lire(bloc, c.par_code) else nil
    local n = if c.monde.temoin then c.monde.temoin(self.familles) else nil
    return d ~= nil and n == self.temoin and math.abs(n - d.temoin) > RETARD
end

-- Rend vrai quand le mod ne doit rien deduire du jeu pour l'instant.
function Suivi:tick(): boolean
    local c = self.coeur
    local chargement, bloc, raison = c.partie.lire()
    if type(chargement) ~= "number" then
        self:noter("absente", "partie : suivi indisponible (" .. tostring(bloc) .. ")")
        return false
    end
    if not c.etat.reglages.suivi then
        if bloc and bloc ~= ETEINT then -- sinon une vieille liste reviendrait le jour ou le suivi est remis
            c.partie.ecrire(chargement, ETEINT)
        end
        if chargement ~= self.chargement then
            self.chargement, c.comptes, c.prises = chargement, {}, {}
        end
        self.coupe = true
        return false
    elseif bloc == ETEINT then
        bloc = nil
    end
    if self.coupe then -- remis en cours de partie : la liste actuelle est la bonne
        self.coupe, self.chargement, self.muette = false, chargement, raison == "not_read"
        self.temoin, self.baisse, self.a_ecrire, self.libre = 0, 0, true, c.horloge
    end
    if chargement ~= self.chargement then
        if self:attendre(chargement) then
            return true
        elseif self:pas_chargee(chargement, bloc) then
            c.journal("partie : une sauvegarde a ete lue sans etre chargee")
            self.chargement, self.muette, self.a_ecrire, self.libre = chargement, raison == "not_read", true, c.horloge + ATTENTE
        else
            self:charger(chargement, bloc, raison)
        end
    end
    self.depart = if c.monde.entrees then c.monde.entrees() else nil -- l'ecran noir peut suivre de tres pres la lecture
    local n = if c.monde.temoin then c.monde.temoin(self.familles) else nil
    if n then
        self:noter("temoin", `partie : temoin du jeu {n}, attendu {self.temoin}`)
        if n >= self.temoin then
            self.a_ecrire = self.a_ecrire or n > self.temoin -- le bloc doit dire ou en etait le jeu, pour pas_chargee
            self.temoin, self.baisse = n, 0
        else -- sans chargement annonce : une nouvelle partie, ou la meme sauvegarde relue aussitot
            self.baisse += 1
            if self.baisse >= CONFIRME then
                self.temoin, self.baisse = n, 0
                c.comptes, c.prises = {}, {}
                local d = if n > 0 and bloc then M.lire(bloc, c.par_code) else nil
                if n == 0 then
                    self:appliquer({ heure = 0, trouvees = {}, actives = {}, bilans = {}, partie = c.maintenant() }, "nouvelle partie")
                    self.libre = 0 -- la liste d'avant ne doit pas aller dans ses sauvegardes
                elseif d then
                    self:appliquer(d, "meme sauvegarde relue")
                end
            end
        end
        c.etat.temoin = self.temoin
    end
    if c.etat.hote == 1 and not c:suivi_permis() and c.etat.reglages.suivi then
        local minutes = math.ceil((c.hote_limite - c.horloge) / 60)
        self:noter("silence" .. minutes, `partie : The Host attend une reponse, premiere ecriture dans {minutes} min au plus`)
    end
    if self.a_ecrire and c:suivi_permis() and not self.muette and self.baisse == 0 and c.horloge >= self.libre then
        if not c.etat.partie then -- distingue deux parties menees en parallele
            c.etat.partie = c.maintenant()
            if c.historique then
                c.historique:nommer(c.etat.partie)
            end
        end
        local neuf = M.coder(c.etat, c.maintenant(), self.temoin)
        if not neuf then
            self.a_ecrire = false
            self:noter("taille", "partie : le bloc ne tient pas")
        elseif c.partie.ecrire(chargement, neuf) then
            self.a_ecrire = false
            self:noter("ecrit", `partie : {#neuf} octets confies a VISE pour la prochaine sauvegarde`)
        end
    end
    return false
end

return M
