--!nonstrict
-- Tous les messages, depuis toujours. La memoire du mod ne garde que les 20 derniers de chaque conversation (memoire.luau) ;
-- ici, chacun est range en une dizaine de lettres : une phrase du mod par son numero (dico_*.luau), une piste par son code.
--
-- Un journal par partie ("h" pour The Host, qui parle du mod et non de la partie) et par contact, en morceaux de 100 messages au plus. On ajoute, on n'efface rien : charger une vieille
-- sauvegarde cache seulement ce qui a suivi, et recharger la plus recente le montre de nouveau.
-- Les morceaux vont dans les coffres, voir coffre.luau : chacun a sa propre place chez VISE, loin de la progression.
local M = {}

M.MORCEAU = 100 -- messages
M.LETTRES = 3600 -- par morceau : un echange entre deux scripts porte 4 096 octets au plus
M.PLACE = 60 * 1024 -- octets par coffre ; VISE en accorde 64 Kio, guillemets et noms compris

-- ---------------------------------------------------------------- nombres

local BASE = 90 -- lettres sures dans un fichier JSON : ni guillemet, ni barre inverse
local LETTRES, VALEURS = {}, {}
for i = 0, BASE - 1 do
    local octet = 35 + i + (if 35 + i >= 92 then 1 else 0)
    LETTRES[i], VALEURS[octet] = string.char(octet), i
end

local function nombre(n: number, chiffres: number): string
    local t = ""
    for _ = 1, chiffres do
        t = LETTRES[n % BASE] .. t
        n = n // BASE
    end
    return t
end

local function lire_nombre(s: string, i: number, chiffres: number): (number, number)
    local n = 0
    for k = i, i + chiffres - 1 do
        n = n * BASE + (VALEURS[string.byte(s, k) or 0] or error("lettre inconnue"))
    end
    return n, i + chiffres
end

-- ---------------------------------------------------------------- textes

-- Une phrase du dictionnaire tient en deux lettres, la premiere sous 80. Au-dela, un signe :
local FIN, ESPACE, LIGNE, TEL_QUEL, COUPE, COLLE = 80, 81, 82, 83, 84, 85
local PREFIXE = 4 -- octets qui rangent les phrases du dictionnaire
local PAR_TICK = 150 -- phrases

local dicos = {}
local function dico(langue: string)
    local d = dicos[langue]
    if not d then
        d = { liste = require("pistes_sms/dico_" .. langue), plates = {}, debuts = {} }
        dicos[langue] = d
    end
    return d
end

-- Classe les phrases d'une langue, un peu a chaque tick : tout d'un coup depasserait ce que VISE accorde. Rend vrai quand
-- c'est fini. D'ici la, ecrire marche deja, en plus long ; lire n'en a pas besoin.
function M.preparer(langue: string): boolean
    local d = dico(langue)
    local fait = #d.plates
    for i = fait + 1, math.min(fait + PAR_TICK, #d.liste) do
        local plate = string.gsub(d.liste[i], "\n", " ")
        local cle = string.sub(plate, 1, PREFIXE)
        d.plates[i], d.debuts[cle] = plate, d.debuts[cle] or {}
        table.insert(d.debuts[cle], i)
    end
    return #d.plates == #d.liste
end

local function lire_texte(s: string, i: number, d): (string, number)
    local t, coupes = {}, {}
    while true do
        local v
        v, i = lire_nombre(s, i, 1)
        if v < FIN then
            local w
            w, i = lire_nombre(s, i, 1)
            table.insert(t, d.liste[v * BASE + w + 1] or "...")
        elseif v == FIN then
            break
        elseif v == ESPACE or v == LIGNE then
            table.insert(t, if v == ESPACE then " " else "\n")
        elseif v == TEL_QUEL then
            local n
            n, i = lire_nombre(s, i, 1)
            table.insert(t, string.sub(s, i, i + n - 1))
            i += n
        else
            local ou
            ou, i = lire_nombre(s, i, 2)
            table.insert(coupes, { ou, if v == COUPE then "\n" else " " })
        end
    end
    local texte = table.concat(t)
    for _, c in coupes do
        texte = string.sub(texte, 1, c[1] - 1) .. c[2] .. string.sub(texte, c[1] + 1)
    end
    return texte, i
end

local function ecrire_texte(texte: string, d): string
    local plat = string.gsub(texte, "\n", " ")
    local t, i, libre = {}, 1, 1 -- libre : debut de ce qu'aucune phrase ne couvre
    local function tel_quel(fin: number)
        while libre <= fin do
            local n = math.min(fin - libre + 1, BASE - 1)
            table.insert(t, LETTRES[TEL_QUEL] .. LETTRES[n] .. string.sub(texte, libre, libre + n - 1))
            libre += n
        end
    end
    local coupes = {}
    while i <= #plat do
        local mieux, longueur = nil, 0
        for _, id in d.debuts[string.sub(plat, i, i + PREFIXE - 1)] or {} do
            local phrase = d.plates[id]
            if #phrase > longueur and string.sub(plat, i, i + #phrase - 1) == phrase then
                mieux, longueur = id, #phrase
            end
        end
        if mieux then
            tel_quel(i - 1)
            table.insert(t, nombre(mieux - 1, 2))
            local phrase = d.liste[mieux]
            if string.sub(texte, i, i + longueur - 1) ~= phrase then -- memes mots, retours a la ligne ailleurs
                for k = 1, longueur do
                    local voulu = string.sub(texte, i + k - 1, i + k - 1)
                    if voulu ~= string.sub(phrase, k, k) then
                        table.insert(coupes, LETTRES[if voulu == "\n" then COUPE else COLLE] .. nombre(i + k - 1, 2))
                    end
                end
            end
            i += longueur
            libre = i
        elseif libre == i and string.sub(plat, i, i) == " " then -- entre deux phrases
            table.insert(t, LETTRES[if string.sub(texte, i, i) == "\n" then LIGNE else ESPACE])
            i += 1
            libre = i
        else
            i += 1
        end
    end
    tel_quel(#texte)
    local code = table.concat(t) .. table.concat(coupes) .. LETTRES[FIN]
    if #texte >= BASE * BASE or lire_texte(code, 1, d) ~= texte then -- jamais vu ; mieux vaut long que faux
        t, coupes, libre = {}, {}, 1
        tel_quel(#texte)
        code = table.concat(t) .. LETTRES[FIN]
    end
    return code
end

-- ---------------------------------------------------------------- messages

local LANGUES = { "fr", "en", "es" }
local AUTEURS = { "contact", "jason", "lucia" }
local SERIES = { "debut", "milieu", "fin" }
local PROCHE = 80 * BASE -- secondes depuis le message d'avant, sur deux lettres
local SANS_HEURE = 24 * 60
local HORS_CODE = 90 ^ 4 - 1 -- un code de nos contacts n'est pas un nombre

local function ecrire_code(code: string): string
    local n = if string.find(code, "^%x%x%x%x%x%x$") and string.lower(code) == code then tonumber(code, 16) else nil
    return if n then nombre(n, 4) else nombre(HORS_CODE, 4) .. LETTRES[#code] .. code
end

local function lire_code(s: string, i: number): (string, number)
    local n
    n, i = lire_nombre(s, i, 4)
    if n ~= HORS_CODE then
        return string.format("%06x", n), i
    end
    n, i = lire_nombre(s, i, 1)
    return string.sub(s, i, i + n - 1), i + n
end

-- avant : l'heure du message precedent du morceau, 0 au debut.
function M.coder(m, langue: string, avant: number): string
    local genre = if m.p then 0 elseif m.r then 1 else 2
    local rang = table.find(LANGUES, langue) or 1
    local h, minutes = string.match(m.c or "", "^(%d%d):(%d%d)$")
    local ecart = m.h - avant
    local tete = LETTRES[genre + 3 * ((table.find(AUTEURS, m.d) or 1) - 1) + 9 * (rang - 1)]
        .. (if ecart >= 0 and ecart < PROCHE then nombre(ecart, 2) else LETTRES[PROCHE // BASE] .. nombre(m.h, 5))
        .. nombre(if h then tonumber(h) :: number * 60 + tonumber(minutes) :: number else SANS_HEURE, 2)
    if m.p then
        return tete .. ecrire_code(m.p) .. LETTRES[table.find(SERIES, m.s) or 0]
    elseif m.r then
        return tete .. ecrire_code(m.r) .. LETTRES[math.clamp(m.i or 0, 0, BASE - 1)] .. (if m.a then LETTRES[1] .. ecrire_texte(m.a, dico(LANGUES[rang])) else LETTRES[0])
    end
    return tete .. ecrire_texte(m.t, dico(LANGUES[rang]))
end

function M.decoder(s: string, i: number, avant: number)
    local m, v = {}, nil
    v, i = lire_nombre(s, i, 1)
    local genre, langue = v % 3, LANGUES[v // 9 + 1]
    m.d = AUTEURS[v // 3 % 3 + 1]
    v, i = lire_nombre(s, i, 1)
    if v * BASE >= PROCHE then
        m.h, i = lire_nombre(s, i, 5)
    else
        local w
        w, i = lire_nombre(s, i, 1)
        m.h = avant + v * BASE + w
    end
    v, i = lire_nombre(s, i, 2)
    m.c = if v < SANS_HEURE then string.format("%02d:%02d", v // 60, v % 60) else nil
    if genre == 2 then
        m.t, i = lire_texte(s, i, dico(langue))
        return m, i
    end
    local code
    code, i = lire_code(s, i)
    v, i = lire_nombre(s, i, 1)
    if genre == 0 then
        m.p, m.s = code, SERIES[v]
        return m, i
    end
    m.r, m.i = code, if v > 0 then v else nil
    v, i = lire_nombre(s, i, 1)
    if v == 1 then
        m.a, i = lire_texte(s, i, dico(langue))
    end
    return m, i
end

-- ---------------------------------------------------------------- journal

-- Chaque message a une adresse, m.n : morceau * 1000 + rang. Elle grandit toujours dans une conversation.
local RANGS = 1000
M.CLES = 256 -- cles que VISE accorde a un script
M.PAGE = 3600 -- octets de chargements par cle : VISE refuse un evenement de plus de 4096 octets

-- Le nom d'une cle de la partie sans numero, quand elle en recoit un ; nil pour les autres cles.
local function renommee(cle: string, partie: number): string?
    local suite = string.match(cle, "^0:(.+)$")
    if suite then
        return `{partie}:{suite}`
    end
    suite = string.match(cle, "^chargements:0(.*)$")
    return if suite and (suite == "" or string.sub(suite, 1, 1) == ".") then `chargements:{partie}{suite}` else nil
end

local function partie_de(cle: string): string
    return string.match(cle, "^chargements:(%w+)") or string.match(cle, "^(%w+):") or ""
end

local Historique = {}
Historique.__index = Historique

-- Rend nil si un coffre manque. Si l'un d'eux se tait plus tard, `muet` devient vrai : ne plus rien ajouter.
-- coffres : { cles() -> { cle -> octets } | nil, lire(cle) -> texte | nil, ecrire(cle, texte | nil) -> boolean }
function M.nouveau(coffres, journal: (string) -> ())
    local self = setmetatable({ coffres = {}, journal = journal, ou = {}, tailles = {}, textes = {}, lus = {}, derniers = {}, sales = {}, parties = {}, signale = {} }, Historique)
    for i, c in coffres do
        local cles = c.cles()
        if not cles then -- ecrire sans savoir ce qu'il contient ferait deux versions du meme morceau
            if i > 1 then
                journal(`historique : le coffre {i} ne repond pas, seuls les derniers messages sont gardes cette fois`)
            end
            return nil
        else
            table.insert(self.coffres, c)
            local taille = 0
            for cle, octets in cles do
                if self.ou[cle] then -- coupure pendant un changement de coffre : l'ancienne version est le debut de la neuve
                    local autre = self.coffres[self.ou[cle]]
                    local a, b = autre.lire(cle), c.lire(cle)
                    if type(a) ~= "string" or type(b) ~= "string" then
                        return nil
                    end
                    local garde = #a >= #b
                    local longue, courte = if garde then a else b, if garde then b else a
                    if string.sub(longue, 1, #courte) == courte or string.find(cle, "^chargements:") then
                        (if garde then c else autre).ecrire(cle, nil)
                    end
                    if garde then
                        continue
                    end
                end
                self.ou[cle], self.tailles[cle] = #self.coffres, octets
                taille += octets + #cle + 8
                local fil, k = string.match(cle, "^(.+):(%d+)$")
                if fil then
                    self.derniers[fil] = math.max(self.derniers[fil] or 0, tonumber(k) :: number)
                end
            end
        end
    end
    return if #self.coffres > 0 then self else nil
end

function Historique:noter(cle: string, texte: string)
    if not self.signale[cle] then
        self.signale[cle] = true
        self.journal("historique : " .. texte)
    end
end

function Historique:texte(cle: string): string
    local t = self.textes[cle]
    if not t then
        t = if self.ou[cle] then self.coffres[self.ou[cle]].lire(cle) else ""
        if type(t) ~= "string" then -- la cle existe : le coffre ne repond plus, et ce vide ne doit pas la remplacer
            self.muet = true
            return ""
        end
        self.textes[cle] = t
    end
    return t
end

local function fil_de(partie: any, genre: string): string
    return `{partie or 0}:{genre}`
end

-- Les messages d'un morceau. Un morceau abime rend ce qui se lit encore.
function Historique:morceau(fil: string, k: number)
    local cle = `{fil}:{k}`
    if not self.lus[cle] then
        local s, liste, i, h = self:texte(cle), {}, 1, 0
        while i <= #s do
            local ok, m, suite = pcall(M.decoder, s, i, h)
            if not ok then
                self:noter(cle, `le morceau {cle} est abime apres {#liste} messages`)
                break
            end
            table.insert(liste, m)
            m.n, h, i = k * RANGS + #liste, m.h, suite
        end
        if self.muet then
            return liste
        end
        self.lus[cle] = liste
    end
    return self.lus[cle]
end

-- Les chargements d'une partie : { h = heure de la sauvegarde, t = heure du chargement }, et l'heure du dernier message.
function Historique:partie(partie: any)
    local cle = `chargements:{partie or 0}`
    local p = self.parties[cle]
    if not p then
        p = { h = 0, liste = {}, cle = cle, code = "" }
        local s, page = self:texte(cle), 1
        pcall(function()
            if s ~= "" then
                p.h = lire_nombre(s, 1, 5)
                s = string.sub(s, 6)
            end
            while s ~= "" do
                for i = 1, #s - 9, 10 do
                    table.insert(p.liste, { h = lire_nombre(s, i, 5), t = lire_nombre(s, i + 5, 5) })
                    p.code ..= string.sub(s, i, i + 9)
                end
                page += 1
                s = self:texte(`{cle}.{page}`)
            end
        end)
        self.parties[cle] = p
    end
    if not p.cachent then -- ceux qui comptent : le dernier, puis le dernier d'avant sa sauvegarde, et ainsi de suite
        p.cachent = {}
        local x = math.huge
        for i = #p.liste, 1, -1 do
            if p.liste[i].t <= x then
                table.insert(p.cachent, p.liste[i])
                x = p.liste[i].h
            end
        end
    end
    return p
end

-- La premiere page commence par l'heure du dernier message, qui change a chaque message.
function Historique:garder_partie(p)
    self.textes[p.cle], self.sales[p.cle] = nombre(p.h, 5) .. string.sub(p.code, 1, M.PAGE), true
end

-- La sauvegarde ecrite a l'heure `h` est chargee a l'heure `t` : ce qui a ete dit entre les deux n'a pas eu lieu.
function Historique:charger(partie: any, h: number, t: number)
    self.actuelle = tostring(partie or 0)
    local p = self:partie(partie)
    if self.muet then
        return
    end
    local dernier = p.liste[#p.liste]
    h, t = math.floor(h), math.floor(t)
    if h >= t or (h >= p.h and (not dernier or h >= dernier.t)) then
        return -- rien a cacher
    end
    if dernier and t <= dernier.t then
        t = dernier.t + 1
    end
    h = math.max(0, h)
    table.insert(p.liste, { h = h, t = t })
    p.code, p.cachent = p.code .. nombre(h, 5) .. nombre(t, 5), nil
    self:garder_partie(p)
    local page = (#p.code - 1) // M.PAGE
    if page > 0 then
        local cle = `{p.cle}.{page + 1}`
        self.textes[cle], self.sales[cle] = string.sub(p.code, page * M.PAGE + 1), true
    end
end

function Historique:ajouter(partie: any, genre: string, m, langue: string): number?
    self.actuelle = if partie == "h" then self.actuelle else tostring(partie or 0)
    local fil, p = fil_de(partie, genre), self:partie(partie)
    local dernier = p.liste[#p.liste]
    local copie = table.clone(m)
    copie.h = math.max(math.floor(m.h), if dernier then dernier.t + 1 else 0)
    local k = self.derniers[fil] or 1
    local liste = self:morceau(fil, k)
    if self.muet then -- sans adresse : l'historique l'apprendra au prochain lancement
        return nil
    end
    local h = if #liste > 0 then liste[#liste].h else 0
    copie.h = math.max(copie.h, h)
    local code = M.coder(copie, langue, h)
    local cle = `{fil}:{k}`
    if #liste >= M.MORCEAU or #self:texte(cle) + #code > M.LETTRES then
        k += 1
        liste, cle, code = self:morceau(fil, k), `{fil}:{k}`, M.coder(copie, langue, 0)
    end
    copie.n = k * RANGS + #liste + 1
    table.insert(liste, copie)
    self.derniers[fil], self.textes[cle], self.sales[cle] = k, self:texte(cle) .. code, true
    if copie.h > p.h then
        p.h = copie.h
        self:garder_partie(p)
    end
    return copie.n
end

-- Remonte les messages visibles depuis l'adresse `avant` (nil : la fin) ; `prendre` rend vrai pour s'arreter. Rend
-- l'adresse d'ou reprendre, nil quand il n'y a plus rien avant. Deux morceaux par appel : un tick a ses limites.
function Historique:parcourir(partie: any, genre: string, avant: number?, prendre: (any) -> boolean): number?
    local fil, cachent, c = fil_de(partie, genre), self:partie(partie).cachent, 1
    local k, rang = self.derniers[fil] or 0, math.huge
    if avant then
        k, rang = math.min(k, avant // RANGS), avant % RANGS - 1
    end
    local lus = 0
    while k >= 1 do
        local liste = self:morceau(fil, k)
        for i = math.min(rang, #liste), 1, -1 do
            local m = liste[i]
            while cachent[c] and m.h <= cachent[c].h do -- du plus recent au plus ancien, comme les messages
                c += 1
            end
            if not (cachent[c] and m.h <= cachent[c].t) and prendre(m) then
                return if i > 1 or k > 1 then k * RANGS + i else nil
            end
        end
        k, rang, lus = k - 1, math.huge, lus + 1
        if lus == 2 and k >= 1 then
            return k * RANGS + RANGS - 1
        end
    end
    return nil
end

-- Les `voulu` messages visibles, ou moins, qui precedent l'adresse `avant`, du plus ancien au plus recent, et l'adresse
-- d'ou reprendre.
function Historique:avant(partie: any, genre: string, avant: number?, voulu: number)
    local t = {}
    local suite = self:parcourir(partie, genre, avant, function(m)
        table.insert(t, m)
        return #t == voulu
    end)
    return M.inverser(t), suite
end

function Historique:connait(partie: any, genre: string): boolean
    return self.derniers[fil_de(partie, genre)] ~= nil
end

function M.inverser(t)
    local r = table.create(#t)
    for i = #t, 1, -1 do
        table.insert(r, t[i])
    end
    return r
end

-- Range les messages que le journal n'a pas encore : ceux d'avant cette version, ou d'une session coupee net.
function Historique:rattraper(partie: any, genre: string, messages, langue: string): boolean
    local fil = fil_de(partie, genre)
    local k = self.derniers[fil]
    local dernier, change = if k then k * RANGS + #self:morceau(fil, k) else 0, false
    if self.muet then
        return false
    end
    for _, m in messages do
        if not m.n or m.n > dernier then
            m.n, change = self:ajouter(partie, genre, m, langue), true
        end
    end
    return change
end

-- La partie en cours recoit son numero : ce qui a deja ete dit la suit.
function Historique:nommer(partie: number)
    for cle in table.clone(self.ou) do
        if renommee(cle, partie) then
            self:texte(cle)
        end
    end
    if self.muet then
        return
    end
    self.actuelle = tostring(partie)
    for cle, texte in table.clone(self.textes) do
        local neuve = renommee(cle, partie)
        if neuve and texte ~= "" then
            self.textes[neuve], self.sales[neuve] = texte, true
            self.textes[cle], self.sales[cle], self.lus[cle] = "", true, nil
        end
    end
    for fil, k in table.clone(self.derniers) do
        local genre = string.match(fil, "^0:(.+)$")
        if genre then
            self.derniers[fil], self.derniers[`{partie}:{genre}`] = nil, k
        end
    end
    self.parties = {}
end

-- ---------------------------------------------------------------- coffres

-- Octets et cles deja pris dans un coffre, sans compter la cle qu'on veut y ecrire.
function Historique:occupe(coffre: number, sauf: string): (number, number)
    local octets, cles = 0, 0
    for cle, ou in self.ou do
        if ou == coffre and cle ~= sauf then
            octets += self.tailles[cle] + #cle + 8
            cles += 1
        end
    end
    return octets, cles
end

function Historique:enlever(cle: string)
    if self.ou[cle] and self.coffres[self.ou[cle]].ecrire(cle, nil) then
        self.ou[cle], self.tailles[cle] = nil, nil
    end
end

-- Aucune conversation n'a plus d'un morceau : la partie jouee il y a le plus longtemps laisse sa place, jamais celle
-- qu'on est en train d'ecrire.
function Historique:oublier_partie(actuelle: string): boolean
    local choisie, heure = nil, math.huge
    local vues = { [actuelle] = true, [self.actuelle or ""] = true, h = true, ["0"] = true, [""] = true }
    for cle in self.ou do
        local partie = partie_de(cle)
        if not vues[partie] then
            vues[partie] = true
            local h = self:partie(partie).h
            if self.muet then
                return false
            elseif h < heure then
                choisie, heure = partie, h
            end
        end
    end
    if not choisie then
        return false
    end
    self:noter("parties", "plus de place, les messages de la plus vieille partie s'en vont")
    local fait = false
    for cle in table.clone(self.ou) do
        if partie_de(cle) == choisie then
            self:enlever(cle)
            fait = fait or self.ou[cle] == nil
            self.textes[cle], self.lus[cle], self.sales[cle] = nil, nil, nil
        end
    end
    for fil in table.clone(self.derniers) do
        if partie_de(fil) == choisie then
            self.derniers[fil] = nil
        end
    end
    self.parties[`chargements:{choisie}`] = nil
    return fait
end

-- Tout est plein, apres des milliers de messages : le plus vieux morceau de la plus longue conversation laisse sa place.
function Historique:alleger(pour: string): boolean
    local longs, premiers = {}, {}
    for cle in self.ou do
        local fil, k = string.match(cle, "^(.+):(%d+)$")
        k = tonumber(k)
        if fil and fil ~= "chargements" and k ~= self.derniers[fil] then
            longs[fil] = (longs[fil] or 0) + 1
            premiers[fil] = math.min(premiers[fil] or math.huge, k)
        end
    end
    local choisi = nil
    for fil, n in longs do
        if not choisi or n > longs[choisi] then
            choisi = fil
        end
    end
    if not choisi then
        return self:oublier_partie(partie_de(pour))
    end
    local cle = `{choisi}:{premiers[choisi]}`
    self:noter("plein", "plus de place, les plus vieux messages s'en vont")
    self:enlever(cle)
    self.textes[cle], self.lus[cle], self.sales[cle] = nil, nil, nil
    return self.ou[cle] == nil
end

function Historique:ranger(cle: string, texte: string): boolean
    local ici, taille = self.ou[cle], #texte + #cle + 8
    local ordre = if ici then { ici } else {}
    for coffre in self.coffres do
        if coffre ~= ici then
            table.insert(ordre, coffre)
        end
    end
    for _ = 1, 4 do
        local panne = nil
        for _, coffre in ordre do
            local octets, cles = self:occupe(coffre, cle)
            if octets + taille > M.PLACE or cles >= M.CLES then
                continue
            elseif self.coffres[coffre].ecrire(cle, texte) then
                if ici and ici ~= coffre then
                    self.coffres[ici].ecrire(cle, nil)
                end
                self.ou[cle], self.tailles[cle] = coffre, #texte
                return true
            end
            panne = coffre
        end
        if panne then -- il reste de la place : rien a effacer
            self:noter("panne", `le coffre {panne} n'a pas pu etre ecrit, nouvel essai a la prochaine sauvegarde`)
            return false
        elseif not self:alleger(cle) then
            break
        end
    end
    return false
end

-- Ecrit ce qui a change. Ce qui n'a pas pu l'etre attend la fois suivante.
function Historique:sauver()
    for cle in table.clone(self.sales) do
        local texte = self.textes[cle]
        if texte == "" then
            self:enlever(cle)
            self.sales[cle] = if self.ou[cle] then true else nil
        elseif texte == nil or self:ranger(cle, texte) then
            self.sales[cle] = nil
        end
    end
end

return M
