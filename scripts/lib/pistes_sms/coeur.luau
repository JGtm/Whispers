--!nonstrict
-- Coeur du mod : choisit les pistes, tient les conversations, ecrit les reponses, gere les cercles.
-- Il ne connait ni le telephone ni le jeu. Il parle a deux objets fournis par l'appelant :
--
-- monde (le jeu)
--   disponible() -> boolean          le moment permet un nouveau SMS (pas de mission, de combat...)
--   personnage() -> "jason" | "lucia" | nil
--   langue() -> "fr" | "en" | "es" | nil
--   trouvee(piste) -> boolean | nil  nil si le jeu ne sait pas le dire
--   poser(code, cercles, couleur, icone)  remplace les cercles de cette piste ; cercles = { {x, y, z, r} }, z : le sol
--   retirer(code)
--   geste(personnage)                sort le telephone, puis le range
--   horloge() -> "14:05" | nil        l'heure du jeu, montree a cote d'un message
--   position() -> x, y, z | nil       facultatif : la toute premiere piste est alors choisie pres du joueur,
--                                    et les astuces peuvent partir
--   compte(familles) -> nombre | nil  facultatif : objets trouves dans ces familles (genres[...].compteurs)
--   total(familles) -> nombre | nil   facultatif : objets de ces familles dans tout le jeu
--   statistique(numero) -> nombre | nil  facultatif : un compteur general du jeu (genres[...].statistique)
--   armes() -> nombre | nil           facultatif : armes et versions deja obtenues une fois (genres[...].armes)
--   monte() -> { n, modele, x, y } | nil  facultatif : le dernier vehicule pris ; n change a chaque fois
--   fouilles() -> { {x, y} }          facultatif : contenants vides depuis le dernier appel (genres[...].fouille)
--   guider(x, y) -> boolean           facultatif : met le GPS du jeu sur ce point ; sans argument, l'enleve
--   guide() -> boolean                facultatif : le GPS suit-il encore notre point ?
--   a_pied() -> boolean               facultatif : sans reponse, le joueur est suppose a pied
--   en_vehicule() -> boolean          facultatif : sans reponse, non
--   visible(x, y, z, rayon) -> boolean | nil  facultatif : le joueur voit-il ce point a l'ecran ? nil si le jeu ne sait pas
--                                    le dire ; sans argument, ne plus regarder
--   en_mission() -> boolean           facultatif : une mission lancee pres d'un depart vaut trouvaille
--   missions_comptees() -> boolean    facultatif : le jeu dit de lui-meme quelles missions ont ete lancees
--   decouvert(x, y) -> boolean | nil  facultatif : ce point de la carte est-il sorti du brouillard ? voir brouillard.luau
--   finie(missions) -> boolean | nil  facultatif : une de ces missions de l'histoire est-elle finie ? nil s'il ne sait pas
--
-- Deux sortes de contacts : les uns envoient des pistes, avec une zone. Rita et Wendell
-- (genres[...].astuce) lancent de loin en loin une rumeur vague sur ce qui se trouve pres du joueur.
-- Un contact a souvent un seul sujet. Quand il en a plusieurs (genres[...].sujets = { [nom] = regles }), chaque piste dit le
-- sien (piste.sujet) : l'icone, la facon de reconnaitre la trouvaille et ce qu'en dit le personnage viennent du sujet ; la couleur,
-- la conversation et les encouragements restent ceux du contact.
-- A part : The Host (genres.host), qui accueille le joueur et lui explique le suivi des sauvegardes.
--
-- canal (une messagerie, voir D-9 du plan)
--   nom ; limites = { longueur = nombre?, interlocuteurs = nombre?, emojis = boolean }
--   partiel = boolean?               ne recoit en entier que la conversation regardee ; les autres n'ont que leur dernier
--                                    message et pas de reponses. Avec tout l'historique a chaque fois, VISE arrete le mod.
--   utilisable() -> boolean
--   brancher(sur)                    sur("ouverte", genre), sur("reponse", genre, choix), sur("reglage", nom, valeur), sur("gps", code, voulu),
--                                    sur("regarder", genre) pour recevoir cette conversation en entier
--   afficher(conversations, reglages) toutes les conversations, la plus recente d'abord, puis les contacts
--                                    muets a qui l'on peut deja demander une piste ; voir vue et vue_reglages
--   carnet(vue)                      facultatif : la reponse a sur("carnet"), voir carnet.luau
--   nouveau(conversation, message)   un message vient d'arriver
--   envoi(personnage, texte)         montre la reponse pendant son envoi
--   arreter()
local Texte = require("pistes_sms/texte")
local Memoire = require("pistes_sms/memoire")
local Brouillard = require("pistes_sms/brouillard")
local Parties = require("pistes_sms/parties")
local Historique = require("pistes_sms/historique")
local Hote = require("pistes_sms/hote")
local Carnet = require("pistes_sms/carnet")
local Emojis = require("pistes_sms/emojis")
local SECTEURS = require("pistes_sms/secteurs")
local VERSION = require("pistes_sms/version")

local LANGUES = { fr = true, en = true, es = true }
local PERSONNAGES = { jason = "Jason", lucia = "Lucia" }
local PREMIERE = { 120, 240 } -- la toute premiere piste arrive vite, pour voir que le mod marche
local REPONSE, REACTION, BILAN = { 3, 6 }, { 4, 8 }, { 3, 5 } -- secondes
local DETECTION, CANAL, SAUVEGARDE = 2, 5, 120 -- secondes
local ESSAIS = 40 -- questions posees au jeu pour un tirage
local PROCHES = 10 -- idem, pour la premiere piste, choisie pres du joueur
-- Rayon en metres du cercle final, centre sur le lieu : EXACT pour une place posee a la main sur une carte (4 m
-- d'ecart median avec le jeu), 5 ecrit dans les donnees pour une place lue dans le jeu, BATIMENT quand on n'en sait pas plus.
local EXACT, BATIMENT = 10, 40
local PRECISIONS = 2
local TAILLES = { grande = 0, moyenne = 1, petite = 2 } -- reglage "zones" : combien de fois la zone est deja reduite de moitie
local DEJA_LA = 80 -- metres : trop pres d'un lieu secret pour en parler, le joueur y est deja
local SUR_PLACE, A_BORD = 20, 150 -- metres : arrive au lieu secret ; tresor pris dans cette epave
local EN_VUE, APPROCHE, IMMOBILE = 30, 60, 3 -- metres : assez pres pour distinguer la chose ; assez pour preparer le regard ;
-- deplacement entre deux regards d'un joueur arrete
local PORTEE, LANCEE = 500, 60 -- metres : une rumeur nait a cette distance ; une mission lancee si pres compte
local LANCEE_SUIVIE = 120 -- idem, pour une rumeur de nuit que le joueur est en train de suivre
local ICONES_THEMES = { banque = "banque", bijoux = "bijoux", preteur = "preteur", gang = "gang", epave = "epave", mer = "ancre", bete = "patte",
    hauteur = "echelle", musique = "note", peur = "fantome", etrange = "oeil" } -- voir jeu.luau
local ZONES_ASTUCE = { [0] = 600, 300, 75 } -- rayon avec la rumeur, puis apres "plus de precision", une fois et deux ; un lieu secret passe tout de suite
-- au second : son indice dit deja quoi chercher. "Je bloque" donne ensuite l'endroit exact
local PLONGE = -3 -- altitude : en dessous, le joueur a la tete sous l'eau
local RAMASSE = 80 -- metres : un compteur qui monte si pres d'un lieu parle de ce lieu
local PRES_VEHICULE, PRES_FOUILLE, PRES_BATIMENT = 60, 15, 40 -- metres : meme idee, pour un vehicule pris ou une boite videe
local PRES_ARMES = 150 -- metres : au-dela, inutile de compter les armes
local AU_REVOIR = 3 -- un contact salue une fois sur trois apres une trouvaille
local PERCHE = 4 -- metres au-dessus du sol : le joueur est monte sur quelque chose
local LOT = 3 -- pistes envoyees d'un coup quand le joueur demande tout
local CHOISIES = 12 -- une piste demandee est tiree parmi les plus proches du joueur
local VOISINES = 40 -- idem, quand il faut ecarter celles que le brouillard de la carte cache encore
local FOURNIR, SUIVANTE = { 2, 4 }, 1.5 -- secondes avant la reponse a une demande, puis entre deux pistes
local HESITATION = 40 -- metres : avec plusieurs zones ouvertes, evite de changer d'avis a mi-chemin
local REPLIQUE, ACCEPTE = { 5, 9 }, { 8, 15 } -- secondes avant que le personnage reponde a une reaction, a une piste
local PRESENTE = { 6, 9 } -- secondes entre la presentation d'un contact et sa premiere piste
local LONGUE = 240 -- octets : au-dela, une piste est coupee en deux bulles
local BILANS = { 5, 10, 25, 50, 75, 100, 150, 200, 250, 300, 350 } -- trouvailles qui meritent un mot
local ENTREE = 50 -- metres : marge autour d'une zone, pour une piste sans endroit exact
local DEVANT = 100 -- metres de l'endroit exact : le joueur a pu voir la chose, il peut dire "trouve"
local ACCUEIL, SILENCE = 20, 5 * 60 -- secondes avant le mot de The Host, puis laissees au joueur pour refuser le suivi
local REPOS = 20 * 60 -- secondes entre une piste et une astuce, dans les deux sens
local SERVI = 5 * 60 -- secondes de repit apres une piste demandee : plus long, un joueur qui demande souvent ne recevrait jamais rien
local PLEIN = 2 / 3 -- vitesse de l'attente quand "Pistes en meme temps" est atteint : des pistes laissees de cote ne font taire personne

local PRENDRE = 15 -- metres de plus que la precision du lieu : de la, on peut avoir pris la chose
local ARRET = 2 -- regards de suite, a pied et tout pres : le joueur s'est arrete, le contact le croit
local CHERCHE = 5 * 60 -- secondes a pied dans une zone mise sur le GPS avant que le contact prenne des nouvelles
local ANCIENS = 20 -- messages rendus a la fois quand le joueur remonte une conversation
local SURPRISE = { attente = 10 * 60, ecart = 5 * 60 } -- secondes : un bon moment pour en parler, et le silence apres un tel message
local CONTROLE = 60 -- secondes de jeu apres un chargement avant de comparer notre liste a ce que dit le jeu

local Coeur = {}
Coeur.__index = Coeur

local function code_de(piste): string
    return string.sub(piste.id, 3, 2 + Memoire.CODE)
end

-- La ou sont rangees les phrases et les comptes d'un sujet ; un contact qui n'en a qu'un garde son propre nom.
local function cle_de(genre: string, sujet: string?): string
    return if sujet then genre .. ":" .. sujet else genre
end

-- o : pistes (genre -> liste), contacts, textes(langue, genre), phrases(langue), genres (jouables),
--     monde, canaux (du prefere au repli), lire(cle), ecrire(cle, valeur) -> boolean, maintenant(), hasard(n), journal(texte)
--     coffres : facultatif, ou garder tous les messages, voir historique.luau
--     partie : facultatif, le bloc du mod dans les sauvegardes du jeu, voir parties.luau
local function nouveau(o)
    local self = setmetatable({}, Coeur)
    for cle, v in o do
        self[cle] = v
    end
    self.regles = {} -- une entree par sujet, voir regle_de : genre, sujet (nil s'il n'y en a qu'un), cle, reglage
    for genre, reglage in o.genres do
        if not reglage.sujets then
            table.insert(self.regles, { genre = genre, cle = genre, reglage = reglage })
        end
        for sujet, regles in reglage.sujets or {} do
            table.insert(self.regles, { genre = genre, sujet = sujet, cle = cle_de(genre, sujet), reglage = regles })
        end
    end
    self.regles_surprises, self.familles_surprises = {}, {} -- voir reperer_surprises
    for _, r in self.regles do
        if r.reglage.surprises then
            table.insert(self.regles_surprises, r)
            for _, f in r.reglage.surprises do
                if not table.find(self.familles_surprises, f) then
                    table.insert(self.familles_surprises, f)
                end
            end
        end
    end
    table.sort(self.regles_surprises, function(a, b) return a.cle < b.cle end)
    self.etat = Memoire.lire(o.lire, o.contacts)
    self.horloge, self.file = 0, {}
    self.a_detecter, self.a_verifier, self.a_sauver = 0, 0, SAUVEGARDE
    self.sale, self.conversations_sales, self.signale = false, {}, {}
    self.propositions = {} -- code de la piste -> reponses deja ecrites, montrees avant d'etre envoyees
    self.comptes = {} -- genre -> trouvailles comptees par le jeu a la derniere lecture
    self.totaux = {} -- genre -> pistes en tout ; ne change jamais
    self.stocks = {} -- genre -> pistes encore a donner, recompte au besoin
    self.visees = {} -- genre -> piste dont parlent les reponses, quand plusieurs sont ouvertes
    self.choisies = {} -- genre -> piste que le joueur a choisie en validant sa carte de zone
    self.loin = {} -- genre -> true : plus rien en terrain connu, on essaie un autre contact
    self.cachees = {} -- code -> true : pistes que le brouillard cache, d'apres le tirage en cours
    self.ecartees = {} -- genre -> pistes remplacees, proposees de nouveau seulement apres les autres
    self.composes = {} -- pistes deja mises en forme
    self.vus = setmetatable({}, { __mode = "k" }) -- message -> sa vue : rafraichir l'appli ne doit pas tout recalculer
    self.ecrit = {} -- genre -> true quand le contact est en train d'ecrire
    self.fils = {} -- genre -> messages arrives pendant la session : la page sait ainsi qu'il y en a un nouveau
    self.prises = {} -- genre -> heure de la derniere trouvaille que le jeu a donnee par son numero
    self.commandes = {} -- genre -> true entre une demande du joueur et l'arrivee des pistes
    self.arrets = {} -- code de la piste -> regards de suite ou le joueur est a pied tout pres, voir reperer_passage
    self.montres = {} -- code d'une rumeur -> rangs des endroits deja donnes, voir autre_lieu
    self.recherches = {} -- code de la piste -> secondes passees a la chercher, depuis que le joueur l'a mise sur le GPS
    self.a_relire = {} -- contacts dont la conversation doit etre accordee a l'historique, un par tick
    self.reprises = {} -- genre -> ou en est la relecture d'une longue conversation, voir relire
    self.chargements = 0 -- la page oublie les anciens messages quand une autre sauvegarde arrive
    self.regardee = nil -- conversation que montre l'appli
    self.gps = nil -- piste que suit le GPS
    self.par_code = {}
    for genre, liste in o.pistes do
        for _, p in liste do
            p.genre, p.code = genre, code_de(p)
            p.exclue = not p.o and o.genres[genre] ~= nil and self:regle_de(p).objet_exige == true -- le jeu ne la reconnaitrait pas
            self.par_code[p.code] = p
        end
    end
    self.reunions = {} -- pistes qui en remplacent de disparues : p.a, leurs codes ; la sauvegarde peut s'en souvenir
    for _, liste in o.pistes do
        for _, p in liste do
            if p.a then
                table.insert(self.reunions, p)
            end
        end
    end
    -- Une piste inconnue s'en va sans bruit.
    for i = #self.etat.actives, 1, -1 do
        if not self.par_code[self.etat.actives[i].p] then
            table.remove(self.etat.actives, i)
        end
    end
    if not self.etat.attente then
        self.etat.attente = self:entre(PREMIERE)
    end
    self.etat.attente_astuce = self.etat.attente_astuce or REPOS
    self.etat.repos = self.etat.repos or 0
    self.hote_suite, self.hote_limite = ACCUEIL, SILENCE
    self.historique = if o.coffres then Historique.nouveau(o.coffres, o.journal) else nil
    if self.historique then
        for genre in self.contacts do -- vide mais connu de l'historique : session coupee pendant un chargement
            if #(self.etat.conversations[genre] or {}) > 0 or self.historique:connait(self:fil(genre), genre) then
                table.insert(self.a_relire, genre)
            end
        end
    end
    self.suivi = if o.partie then Parties.suivre(self) else nil
    self:reunir()
    self:reprendre()
    return self
end

-- Remet sur la carte et dans la conversation ce que les pistes ouvertes attendaient.
function Coeur:reprendre()
    for _, a in self.etat.actives do
        if a.f then -- session coupee entre la trouvaille et la reaction : on reprend a la reponse
            self:programmer(self:entre(REPONSE), function()
                if a.c then -- la conclusion est deja partie : il ne manque que la reaction
                    self:clore(a, self:dernier_mot(a.g))
                else
                    self:repondre(a, true)
                end
            end)
        else
            self:poser(a)
        end
    end
end

-- Une autre partie est chargee : ses trouvailles et ses zones remplacent les notres, et les conversations reviennent
-- a ce qu'elles etaient a cette heure-la. Les reglages restent ceux du joueur.
function Coeur:remplacer(d)
    local e = self.etat
    self:arreter_gps()
    for _, a in e.actives do
        self.monde.retirer(a.p)
    end
    self.file = {}
    for _, t in { self.propositions, self.stocks, self.visees, self.choisies, self.ecartees, self.ecrit, self.commandes, self.prises, self.comptes, self.arrets, self.loin, self.cachees, self.recherches, self.montres, self.a_relire, self.reprises } do
        table.clear(t)
    end
    local meme = d.partie == e.partie -- sinon, aucun message de l'une n'a sa place dans l'autre
    e.mains = if meme then e.mains else ""
    if self.historique then -- il a deja tout appris, voir tick()
        self.historique:charger(d.partie, d.heure, self.maintenant())
    end
    e.trouvees, e.actives, e.bilans, e.partie = d.trouvees, d.actives, d.bilans, d.partie
    self:reunir()
    self.chargements += 1
    for genre, messages in e.conversations do
        if self:est_hote(genre) then -- il parle du mod, pas de la partie
            continue
        end
        while #messages > 0 and (not meme or messages[#messages].h > d.heure) do
            table.remove(messages)
        end
        if self.historique then
            table.insert(self.a_relire, genre)
        else
            e.non_lus[genre] = if e.non_lus[genre] then math.min(e.non_lus[genre], #messages) else nil
        end
        self.fils[genre] = (self.fils[genre] or 0) + 1
        self.conversations_sales[genre] = true
    end
    for _, a in e.actives do
        a.u = self:compte_sur(self.par_code[a.p]) -- absent du bloc ; le compte du jeu est deja celui de cette sauvegarde
    end
    if not self.historique then -- sinon, apres avoir relu la conversation
        for genre in self.genres do
            self:retablir(genre, d.heure)
        end
    end
    if next(e.trouvees) == nil and #e.actives == 0 then
        e.attente, e.dernier = self:entre(PREMIERE), nil
    end
    self:reprendre()
    self.sale = true
    self:viser()
    self:afficher()
end

-- Le message d'une zone ouverte peut avoir quitte la conversation entre-temps : son texte et sa carte servent toujours.
-- sauf : la piste dont le message est justement en train d'arriver.
function Coeur:retablir(genre: string, heure: number, sauf: string?)
    for _, a in self.etat.actives do
        if a.g ~= genre or a.f or a.p == sauf then
            continue
        end
        local messages, present = self.etat.conversations[genre] or {}, false
        self.etat.conversations[genre] = messages
        for _, m in messages do
            present = present or m.p == a.p
        end
        if not present then
            self:inscrire(genre, { d = "contact", p = a.p, h = heure, c = self.monde.horloge() })
        end
    end
end

-- Quel journal de l'historique : The Host parle du mod, pas de la partie.
function Coeur:fil(genre: string): any
    return if self:est_hote(genre) then "h" else self.etat.partie
end

-- Accorde une conversation et l'historique. Au lancement, il apprend les messages qu'il n'a pas ; apres un chargement,
-- c'est lui qui dit ce que cette partie a vecu. Rend vrai quand c'est fini : apres des milliers de messages caches, il
-- faut plusieurs ticks.
function Coeur:relire(genre: string, sauf: string?): boolean
    local e, max = self.etat, Memoire.MESSAGES
    local messages = e.conversations[genre] or {}
    self.historique:rattraper(self:fil(genre), genre, messages, self:langue())
    if self.historique.muet then
        return false
    end
    if (self.chargements > 0 or #messages == 0) and not self:est_hote(genre) then
        local r = self.reprises[genre]
        if not r then
            r = { t = {}, manque = {} } -- t : du plus recent au plus ancien ; manque : les pistes ouvertes pas encore vues
            for _, a in self:ouvertes(genre) do
                r.manque[a.p] = if a.p ~= sauf then true else nil
            end
            self.reprises[genre] = r
        end
        r.avant = self.historique:parcourir(e.partie, genre, r.avant, function(m)
            if #r.t < max or (m.p and r.manque[m.p]) then
                table.insert(r.t, table.clone(m))
                if m.p then
                    r.manque[m.p] = nil
                end
            end
            return #r.t >= max and next(r.manque) == nil
        end)
        if self.historique.muet or r.avant and (#r.t < max or next(r.manque) ~= nil) then
            return false
        end
        self.reprises[genre] = nil
        local relus = Historique.inverser(r.t)
        local dernier = if #relus > 0 then relus[#relus].n else 0
        for _, m in messages do -- arrives pendant la relecture
            if m.n > dernier then
                table.insert(relus, m)
            end
        end
        while #relus > max do
            table.remove(relus, self:perime(relus))
        end
        messages = relus
        e.conversations[genre] = messages
        self:retablir(genre, self.maintenant(), sauf)
        e.non_lus[genre] = if e.non_lus[genre] then math.min(e.non_lus[genre], #messages) else nil
    end
    for _, m in messages do
        self.vus[m] = nil -- sa vue ne connaissait pas son adresse
    end
    self.sale, self.conversations_sales[genre] = true, true
    return true
end

-- Un coffre ne repond plus : jusqu'au prochain lancement, seulement les derniers messages, comme sans historique.
function Coeur:perdre_historique()
    self.journal("historique : un coffre ne repond plus, seuls les derniers messages sont gardes jusqu'au prochain lancement")
    self.historique:sauver()
    self.historique = nil
    local genres = table.clone(self.a_relire)
    table.clear(self.a_relire)
    table.clear(self.reprises)
    for _, genre in if self.chargements > 0 then genres else {} do
        self:retablir(genre, self.maintenant())
    end
    self:afficher()
end

function Coeur:entre(bornes): number
    return bornes[1] + (self.hasard(1001) - 1) / 1000 * (bornes[2] - bornes[1])
end

function Coeur:programmer(delai: number, action: () -> ())
    table.insert(self.file, { t = self.horloge + delai, action = action })
end

-- Une messagerie en panne ne doit pas arreter le mod : l'erreur est notee une fois.
function Coeur:appeler(nom: string, ...)
    local canal = self.canal
    if not canal then
        return nil
    end
    local ok, r = pcall(canal[nom], ...)
    if ok then
        return r
    end
    local cle = canal.nom .. "." .. nom
    if not self.signale[cle] then
        self.signale[cle] = true
        self.journal("messagerie " .. cle .. " : " .. tostring(r))
    end
    return nil
end

-- ---------------------------------------------------------------- langue et textes

function Coeur:langue(): string
    local l = self.etat.reglages.langue
    if l == "auto" then
        l = self.monde.langue()
    end
    return if l and LANGUES[l] then l else "en"
end

-- Ce contact vouvoie Jason et Lucia.
function Coeur:vouvoie(genre: string): boolean
    local regles = self.genres[genre]
    return regles ~= nil and regles.vous == true
end

-- Ce que disent tous les contacts, dans la forme que celui-ci emploie : tu ou vous.
function Coeur:phrases_communes(genre: string)
    local phrases = self.phrases(self:langue())
    return if self:vouvoie(genre) then phrases.contact_vous else phrases.contact
end

-- Ce qui relie les messages entre eux, voir suites_fr.luau.
function Coeur:suites()
    return self.phrases(self:langue()).suites or {}
end

local function heure(horloge: string?): number?
    return if horloge then tonumber(string.sub(horloge, 1, 2)) else nil
end

function Coeur:nuit(): boolean
    local h = heure(self.monde.horloge())
    return h ~= nil and (h >= 21 or h < 6)
end

function Coeur:contact(genre: string)
    local c = self.contacts[genre]
    return c, c.langues[self:langue()]
end

function Coeur:lecteur(): string
    return if self:auteur() == "jason" then "jason" else "lucia"
end

-- Le texte d'une piste. Elle a pu changer de contact depuis que ce message est parti.
function Coeur:indice(code: string, genre: string): string?
    local p, langue = self.par_code[code], self:langue()
    return self.textes(langue, genre)[code] or self.textes(langue, p.genre)[code]
end

function Coeur:texte_de(m, genre: string): string
    if m.t then
        return m.t
    end
    local piste = self.par_code[m.p or m.r]
    if not piste then
        return "..."
    end
    local _, contact = self:contact(genre)
    if m.r then
        if m.a and not m.i and Texte.emoji_seul(m.a) then
            return m.a
        end
        local reaction = (if piste.points then self.textes(self:langue(), genre)["fin:" .. m.r] else nil) -- lieu secret, histoire a suivre
            or contact.reactions[m.i or 0] or Texte.reaction(contact, piste.id)
        return if m.a then m.a .. "\n" .. reaction else reaction
    end
    local salut, h = self:suites().salut, heure(m.c)
    local tard = salut ~= nil and h ~= nil and (h < salut.de or h >= salut.a)
    local cle = table.concat({ self:langue(), m.p, tostring(tard), m.s or "" }, ":")
    if self.composes[cle] then -- la page redemande souvent les memes messages
        return self.composes[cle]
    end
    local corps = self:indice(m.p, genre) or "..."
    if #corps > LONGUE then
        corps = Texte.aerer(corps)
    end
    local texte = Texte.piste(contact, piste.id, corps, function(debut)
        return tard and string.find(debut, salut.motif, 1, true) ~= nil
    end, m.s)
    self.composes[cle] = texte
    return texte
end

-- ---------------------------------------------------------------- conversations

-- Les pistes de ce contact encore a trouver. Une demande peut en ouvrir plusieurs.
function Coeur:ouvertes(genre: string)
    local t = {}
    for _, a in self.etat.actives do
        if a.g == genre and not a.f then
            table.insert(t, a)
        end
    end
    return t
end

-- Les pistes ouvertes dont on peut encore parler. Une piste dont le contact a tout dit, et que le jeu reconnaitra
-- seul, peut ne plus avoir de reponse : elle laisse la parole aux autres.
function Coeur:a_dire(genre: string)
    local ouvertes, t = self:ouvertes(genre), {}
    for _, a in ouvertes do
        if #self:choix_de(a) > 0 then
            table.insert(t, a)
        end
    end
    return if #t > 0 then t else ouvertes
end

-- La piste dont parlent les reponses, s'il y en a plusieurs : celle que le joueur a choisie, sinon celle d'une question du
-- contact, sinon la plus proche. Voir viser.
function Coeur:active(genre: string)
    local ouvertes = self:a_dire(genre)
    for _, a in ouvertes do
        if a.p == self.choisies[genre] then
            return a
        end
    end
    for _, a in ouvertes do
        if a.w then -- le contact a pose une question sur celle-ci
            return a
        end
    end
    for _, a in ouvertes do
        if a.p == self.visees[genre] then
            return a
        end
    end
    if ouvertes[1] then
        return ouvertes[1]
    end
    for _, a in self.etat.actives do
        if a.g == genre then
            return a
        end
    end
    return nil
end

function Coeur:active_de(code: string)
    for _, a in self.etat.actives do
        if a.p == code then
            return a
        end
    end
    return nil
end

function Coeur:viser(): boolean
    local x, y = nil, nil
    if self.monde.position then
        x, y = self.monde.position()
    end
    local change = false
    for genre in self.genres do
        local ouvertes = self:a_dire(genre)
        if x and #ouvertes > 1 then
            local function distance(a)
                local mieux = math.huge
                for _, z in self:cercles(a) do
                    mieux = math.min(mieux, math.sqrt((z.x - x) ^ 2 + (z.y - y) ^ 2))
                end
                return mieux
            end
            local actuelle = self:active(genre)
            local visee, d = actuelle, distance(actuelle) - HESITATION
            for _, a in ouvertes do
                if a.p == self.choisies[genre] then
                    visee = a
                    break
                elseif distance(a) < d then
                    visee, d = a, distance(a)
                end
            end
            if self.visees[genre] ~= visee.p then
                self.visees[genre], change = visee.p, true
            end
        end
    end
    return change
end

-- Un numero par piste ouverte, montre seulement s'il y en a plusieurs : "Zone 2".
function Coeur:numero(genre: string): number
    local pris = {}
    for _, a in self:ouvertes(genre) do
        pris[a.k or 1] = true
    end
    local n = 1
    while pris[n] do
        n += 1
    end
    return n
end

-- Le joueur peut demander une piste quand il n'en a plus en cours chez ce contact. Sinon il en change, voir "autre".
function Coeur:demandable(genre: string): boolean
    if self:est_astuce(genre) or self.commandes[genre] or self.etat.reglages.coupes[genre] then
        return false
    end
    for _, a in self.etat.actives do
        if a.g == genre then
            return false
        end
    end
    return self:stock(genre) > 0
end

-- Aide deja donnee pour une rumeur : 0 la grande zone, 1 et 2 une plus petite, 3 l'endroit exact. Avant la 0.15.0, b sans n = 2 voulait dire
-- la petite zone : une rumeur ouverte depuis la garde, l'endroit exact ne se donne que sur demande.
local function palier_astuce(a): number
    return if not a.b then a.n elseif a.n < #ZONES_ASTUCE then #ZONES_ASTUCE else #ZONES_ASTUCE + 1
end

-- Deux reponses au plus, comme dans le jeu, et toujours dans le meme ordre : de l'aide ("precision", puis "bloque"),
-- puis de quoi changer de piste ("autre"). "trouve" n'apparait que si le jeu ne sait pas dire que l'objet est pris, et
-- une fois le joueur passe pres de l'endroit exact ; sinon la conclusion part toute seule. Une rumeur n'a pas d'"autre" a
-- offrir, mais elle peut avoir plusieurs endroits possibles : "ailleurs" donne le suivant. Le jeu ne voit pas toutes les rencontres : des que sa zone a ete resserree, ou que le joueur est passe sur place, "trouve" est
-- toujours la, et "plus_tard" lui laisse la place.
-- "oui" et "erreur" repondent a un contact qui doute, voir contester.
function Coeur:choix_possibles(genre: string): { string }
    if self:est_hote(genre) then
        return if self.etat.hote == 1 then { "compris", "couper" } else {}
    end
    local a = self:active(genre)
    if self.ecrit[genre] or (a and a.f) then
        return {} -- le contact est en train d'ecrire : on attend son message
    end
    local t = if a then self:choix_de(a) else {}
    if #t < 2 and self:demandable(genre) then
        table.insert(t, "demande")
        if #t < 2 and self:stock(genre) > 1 then
            table.insert(t, "lot")
        end
    end
    return t
end

-- Une rumeur a parfois plusieurs endroits possibles : on n'en montre qu'un a la fois, le plus proche du joueur. nil : il les a
-- tous eus. self.montres (code -> rangs deja donnes) n'est pas sauvegarde : au pire, un endroit revient apres un chargement.
function Coeur:autre_lieu(a): number?
    local points, vus = self.par_code[a.p].points, self.montres[a.p] or {}
    local x, y
    if self.monde.position then
        x, y = self.monde.position()
    end
    local depart = points[a.i] or points[1]
    local mieux, rang = math.huge, nil
    for i, lieu in points do
        local d = (lieu[1] - (x or depart[1])) ^ 2 + (lieu[2] - (y or depart[2])) ^ 2
        if not vus[i] and i ~= (a.i or 1) and d < mieux then
            mieux, rang = d, i
        end
    end
    return rang
end

function Coeur:choix_de(a): { string }
    local p, t = self.par_code[a.p], {}
    if a.w then
        return { "oui", "erreur" }
    end
    if p.points then
        local palier = palier_astuce(a)
        local aide = palier <= #ZONES_ASTUCE
        local dire = not p.o and (palier > 0 or a.v or a.t)
        if aide then
            table.insert(t, if palier < #ZONES_ASTUCE then "precision" else "bloque")
        end
        if not aide and self:autre_lieu(a) then
            table.insert(t, "ailleurs")
        elseif not a.t and not (aide and dire) then
            table.insert(t, "plus_tard")
        end
        if dire then
            table.insert(t, "trouve")
        end
        return t
    end
    if p.l and not a.b then
        table.insert(t, if self:reductible(a) then "precision" else "bloque")
    end
    if not p.o and (a.v or not self.monde.position) then
        table.insert(t, "trouve")
    end
    if #t < 2 and not self.etat.reglages.coupes[a.g] and self:stock(a.g) > 0 then
        table.insert(t, "autre")
    end
    return t
end

-- La phrase exacte que le personnage joue enverra. Elle reste la meme tant qu'elle n'est pas envoyee.
-- Une demande de piste ne depend d'aucune piste : elle est rangee au nom du contact.
function Coeur:proposition(genre: string, choix: string, piste): string
    if self:est_hote(genre) then
        return Hote.textes[self:langue()].reponses[self:auteur()][choix]
    end
    local a = if choix == "demande" or choix == "lot" then nil else piste or self:active(genre)
    local langue, auteur, sujet = self:langue(), self:auteur(), if a then a.p else genre
    local pretes = self.propositions[sujet] or {}
    self.propositions[sujet] = pretes
    local cle = table.concat({ langue, auteur, choix, if a then `{a.n}.{a.i or 1}` else 0, if self:nuit() then "nuit" else "jour" }, ":")
    if not pretes[cle] then
        local voix = self.phrases(langue)[auteur]
        pretes[cle] = if choix == "trouve" then self:conclusion(a, auteur)
            elseif self:est_astuce(genre) and voix.astuces[choix] and not (choix == "precision" and a and a.n > 0) then self:phrase(auteur .. ":astuce", voix.astuces[choix])
            else self:phrase(auteur .. ":" .. choix, voix.demandes[choix])
    end
    return pretes[cle]
end

-- Les regles d'une piste : celles de son sujet, ou celles du contact s'il n'en a qu'un. genre : le contact d'une zone deja
-- ouverte, quand la piste est passee a un autre depuis.
function Coeur:regle_de(p, genre: string?): any
    local reglage = self.genres[genre or p.genre] or {}
    return if reglage.sujets then reglage.sujets[p.sujet] else reglage
end

function Coeur:est_astuce(genre: string): boolean
    return self.genres[genre] ~= nil and self.genres[genre].astuce == true
end

-- a.q est le personnage qui a recu le premier message : l'autre peut s'en amuser en concluant.
function Coeur:conclusion(a, auteur: string): string
    local voix, p = self.phrases(self:langue())[auteur], self.par_code[a.p]
    local cle = cle_de(a.g, p.sujet)
    if a.q and a.q ~= auteur and self.hasard(2) == 1 then
        return self:phrase(auteur .. ":relais", voix.relais)
    elseif self:est_astuce(a.g) then
        if voix.astuces[a.g] then -- un braquage ne se raconte pas comme une rencontre
            return self:phrase(auteur .. ":" .. a.g, voix.astuces[a.g])
        end
        return self:phrase(auteur .. ":vu", voix.astuces.trouve)
    elseif self:regle_de(p, a.g).sur_place then -- rien a ramasser : seules ses propres phrases conviennent
        return self:phrase(auteur .. ":" .. cle, { entieres = voix.contacts[cle] })
    end
    return self:phrase(auteur, voix, voix.contacts[cle])
end

-- La piste dont ce message porte la carte de zone. Celle d'une piste reste sous son indice. Celle d'une rumeur suit le
-- dernier message du contact, la ou le joueur lit.
function Coeur:piste_portee(m, genre: string)
    if not self:est_astuce(genre) then
        return if m.p and self:dernier_envoi(m, genre) then self:active_de(m.p) else nil
    end
    local a, messages = self:active(genre), self.etat.conversations[genre] or {}
    for i = if a then #messages else 0, 1, -1 do
        if not PERSONNAGES[messages[i].d] then
            return if messages[i] == m then a else nil
        end
    end
    return nil
end

-- Un indice ecarte peut etre propose de nouveau : seul son dernier envoi porte la carte.
function Coeur:dernier_envoi(m, genre: string): boolean
    local messages = self.etat.conversations[genre] or {}
    for i = #messages, 1, -1 do
        if messages[i].p == m.p then
            return messages[i] == m
        end
    end
    return true -- un ancien message, relu dans l'historique
end

function Coeur:vue_message(m, genre: string)
    local vue = self.vus[m]
    if not vue or vue.langue ~= self:langue() or vue.canal ~= self.canal or vue.lecteur ~= self:lecteur() then
        vue = self:composer(m, genre)
        self.vus[m] = vue
    end
    local a, sienne = self:piste_portee(m, genre), if m.p then self:active_de(m.p) else nil
    if a and not a.f and self.monde.guider and #self:cercles(a) > 0 then
        vue = table.clone(vue)
        vue.zone = { code = a.p, titre = self:titre_zone(a), gps = self.gps == a.p }
    elseif m.p and self.monde.guider and self.par_code[m.p] and (not sienne or sienne.f) and self:dernier_envoi(m, genre) then
        vue = table.clone(vue)
        vue.finie = self:zone_finie(m.p)
    end
    return vue
end

local function plusieurs_quartiers(noms: { string }): boolean
    for _, nom in noms do
        if nom ~= noms[1] then
            return true
        end
    end
    return false
end

-- La carte d'une zone fermee reste sous son indice, sans GPS : le nom du quartier, et si la chose a ete trouvee.
-- Une rumeur a plusieurs endroits dit celui ou elle s'est fermee. Fermee avant la 0.33.1, on ne le sait plus : "zone de
-- recherche", sauf si tous ses endroits sont dans le meme quartier.
function Coeur:zone_finie(code: string)
    local a, noms, quartier = self:active_de(code), SECTEURS[code], nil
    if a then
        quartier = self:secteur(a)
    elseif noms then
        quartier = noms[Memoire.endroit(self.etat, code)]
        if not quartier and not plusieurs_quartiers(noms) then
            quartier = noms[1]
        end
    else
        quartier = self.par_code[code].s
    end
    return { titre = quartier or self.phrases(self:langue()).interface.zone, trouvee = a ~= nil or self.etat.trouvees[code] == true }
end

function Coeur:composer(m, genre: string)
    local limites = self.canal.limites
    local texte = self:texte_de(m, genre)
    if not limites.emojis then
        texte = Texte.sans_emojis(texte)
    end
    local bulles = Texte.bulles(texte)
    texte = Texte.ligne(texte)
    local moi = PERSONNAGES[m.d] ~= nil
    return {
        langue = self:langue(), canal = self.canal, lecteur = self:lecteur(),
        de = if moi then m.d else self.contacts[genre].id,
        nom = PERSONNAGES[m.d] or self.contacts[genre].nom,
        moi = moi, n = m.n, heure = m.h, horloge = m.c, texte = texte, bulles = bulles,
        parties = if limites.longueur then Texte.decouper(texte, limites.longueur) else { texte },
    }
end

function Coeur:nom_zone(a): string?
    if #self:ouvertes(a.g) < 2 then
        return nil
    end
    return (string.gsub(self.phrases(self:langue()).interface.zone_n, "{n}", tostring(a.k or 1)))
end

-- Le quartier de la zone. Une rumeur en a un par endroit possible. nil : jamais avec nos donnees, voir astuces.test.luau.
function Coeur:secteur(a): string?
    local noms = SECTEURS[a.p]
    return if noms then noms[a.i or 1] or noms[1] else self.par_code[a.p].s
end

function Coeur:titre_zone(a): string
    local secteur = self:secteur(a)
    return (self:nom_zone(a) or self.phrases(self:langue()).interface.zone) .. (if secteur then " · " .. secteur else "")
end

function Coeur:vue(genre: string)
    local c, contact = self:contact(genre)
    local participants = { { id = c.id, nom = c.nom } }
    if (self.canal.limites.interlocuteurs or 3) >= 3 then
        for _, id in { "jason", "lucia" } do
            table.insert(participants, { id = id, nom = PERSONNAGES[id] })
        end
    end
    local v = { id = genre, type = contact.type, role = contact.role, participants = participants, messages = {}, choix = {},
        auteur = self:auteur(), non_lus = self.etat.non_lus[genre] or 0,
        ecrit = self.ecrit[genre], suite = self.fils[genre] or 0, symboles = self:symboles(genre) }
    local messages = self.etat.conversations[genre] or {}
    if self.canal.partiel and self.regardee ~= genre then
        v.partiel = true
        if #messages > 0 then
            v.messages[1] = self:vue_message(messages[#messages], genre)
        end
        return v
    end
    for _, m in messages do
        table.insert(v.messages, self:vue_message(m, genre))
    end
    if self.historique then
        v.debut, v.epoque = self:debut(messages), table.concat({ self:langue(), self:lecteur(), self.chargements }, ":")
    end
    local boutons = self.phrases(self:langue()).boutons
    local a = self:active(genre)
    if a and not a.f and #self:ouvertes(genre) > 1 then -- de quelle zone parlent les reponses, et pourquoi elle
        local i = self.phrases(self:langue()).interface
        local proche = self.monde.position ~= nil and self.choisies[genre] ~= a.p and not a.w
        v.cible = (string.gsub(if proche then i.pour_proche else i.pour, "{n}", tostring(a.k or 1)))
    end
    for _, id in self:choix_possibles(genre) do
        local texte = boutons[id] -- une messagerie aux lignes courtes garde le libelle court
        if not self.canal.limites.longueur then
            texte = self:proposition(genre, id)
            texte = if self.canal.limites.emojis then texte else Texte.sans_emojis(texte)
        end
        table.insert(v.choix, { id = id, texte = texte })
    end
    if #v.choix == 0 and not v.ecrit and not (a and a.f) then
        v.pause = self:pause(genre, c.nom)
    end
    return v
end

-- L'adresse d'ou remonter la conversation. La piste d'une zone ouverte peut etre restee devant des messages deja partis :
-- on s'arrete au premier trou.
function Coeur:debut(messages): number?
    local debut = nil
    for i = #messages, 1, -1 do
        local n = messages[i].n
        if not n or (debut and n ~= debut - 1 and not (debut % 1000 == 1 and n // 1000 == debut // 1000 - 1)) then
            break
        end
        debut = n
    end
    return debut
end

-- Les messages d'avant, pour la page qui remonte.
function Coeur:anciens(genre: string, avant: number)
    local messages, debut = self.historique:avant(self:fil(genre), genre, avant, ANCIENS)
    local vues = {}
    for _, m in messages do
        table.insert(vues, self:vue_message(m, genre))
    end
    self:appeler("anciens", { id = genre, avant = avant, debut = debut, messages = vues, auteur = self:auteur() })
end

-- Rien a envoyer : une pastille grise dit pourquoi, comme "X a coupe ses notifications" dans une messagerie.
function Coeur:pause(genre: string, nom: string): string?
    local cle = if self:est_hote(genre) then "pause_hote"
        elseif self:est_astuce(genre) then "pause_rumeur"
        elseif self.etat.reglages.coupes[genre] then "pause_coupe"
        elseif #self:ouvertes(genre) > 0 then "pause_attend"
        else "pause_vide"
    local texte = self.phrases(self:langue()).interface[cle]
    return if texte then (string.gsub(texte, "{nom}", function() return nom end)) else nil
end

-- De quoi dessiner une page de reglages, textes compris. Un nom de reglage se renvoie tel quel par "reglage".
function Coeur:vue_reglages()
    local r, contacts = self.etat.reglages, {}
    for genre in self.genres do
        if self:est_hote(genre) then -- il n'ecrit qu'une fois : rien a couper
            continue
        end
        local c, contact = self:contact(genre)
        table.insert(contacts, { id = genre, contact = c.id, nom = c.nom, type = contact.type, coupe = r.coupes[genre] == true })
    end
    table.sort(contacts, function(a, b)
        return a.nom < b.nom
    end)
    return {
        version = VERSION, langue = self:langue(), textes = self.phrases(self:langue()).interface, contacts = contacts,
        credits = if self.credits then self.credits(self:langue()) else {},
        frequences = { "souvent", "normal", "rare", "pause" }, astuces = { "jamais", "rare", "normal" },
        zones = { "grande", "moyenne", "petite" }, cartes = { "alentours", "decouvertes", "partout" },
        themes = Memoire.THEMES, bulles = Memoire.BULLES, portraits = Memoire.PORTRAITS, auteur = self:auteur(),
        valeurs = { frequence = r.frequence, astuces = r.astuces, max_actives = r.max_actives, zones = r.zones, carte = r.carte,
            theme = r.theme, bulles = r.bulles, portraits = r.portraits,
            langue = r.langue, geste = r.geste, tous = r.tous,
            suivi = if self.suivi then r.suivi else nil },
    }
end

-- Un contact arrive dans l'appli avec son premier message, sauf si le joueur veut les voir tous.
function Coeur:dans_appli(genre: string): boolean
    local messages = self.etat.conversations[genre]
    return (messages ~= nil and #messages > 0) or (self.etat.reglages.tous and self:demandable(genre))
end

function Coeur:afficher()
    if not self.canal then
        return
    end
    local vues = {}
    for genre in self.genres do
        if self:dans_appli(genre) then
            table.insert(vues, self:vue(genre))
        end
    end
    local function heure(v): number
        return if #v.messages > 0 then v.messages[#v.messages].heure else 0
    end
    table.sort(vues, function(a, b)
        local ha, hb = heure(a), heure(b)
        return if ha == hb then a.participants[1].nom < b.participants[1].nom else ha > hb
    end)
    self:appeler("afficher", vues, self:vue_reglages())
end

-- Le message a oublier : le plus ancien, sauf la piste d'une zone encore ouverte. Son texte et sa carte servent toujours.
function Coeur:perime(messages): number
    for i, m in messages do
        local a = if m.p then self:active_de(m.p) else nil
        if not a or a.f then
            return i
        end
    end
    return 1
end

-- Range un message a la fin de la conversation, et dans l'historique.
function Coeur:inscrire(genre: string, m)
    local messages = self.etat.conversations[genre] or {}
    self.etat.conversations[genre] = messages
    if self.historique then
        local i = table.find(self.a_relire, genre)
        if i then
            table.remove(self.a_relire, i)
            if not self:relire(genre, m.p) then -- la suite plus tard : elle se placera devant ce message
                table.insert(self.a_relire, 1, genre)
            end
            messages = self.etat.conversations[genre] or messages
        end
        m.n = self.historique:ajouter(self:fil(genre), genre, m, self:langue()) -- nil si un coffre s'est tu, voir tick
    end
    table.insert(messages, m)
    while #messages > Memoire.MESSAGES do
        table.remove(messages, self:perime(messages))
    end
    self.conversations_sales[genre] = true
end

function Coeur:message(genre: string, m)
    m.h, m.c = self.maintenant(), self.monde.horloge()
    if not PERSONNAGES[m.d] then
        self.ecrit[genre] = self.commandes[genre] -- une commande en cours : il continue d'ecrire
    end
    self:inscrire(genre, m)
    self.fils[genre] = (self.fils[genre] or 0) + 1
    self.sale = true
    if not PERSONNAGES[m.d] then
        self.etat.non_lus[genre] = (self.etat.non_lus[genre] or 0) + 1
        if self.canal then
            self:appeler("nouveau", self:vue(genre), self:vue_message(m, genre))
        end
    end
    self:afficher()
end

function Coeur:auteur(): string
    self.dernier_auteur = self.monde.personnage() or self.dernier_auteur or "jason"
    return self.dernier_auteur
end

-- ---------------------------------------------------------------- cercles

local function final(p): number
    return if not p.l then EXACT elseif p.l.batiment then BATIMENT else p.l.r or EXACT
end

-- Rumeurs, avant "je bloque" : le lieu est dans le cercle, jamais au centre. Le point GPS ne doit pas le trahir.
local function decale(code: string, x: number, y: number, z: number, r: number)
    local angle = Texte.graine(code .. "angle") % 360 * math.pi / 180
    return { x = x + math.cos(angle) * r * 0.6, y = y + math.sin(angle) * r * 0.6, z = z, r = r }
end

-- Rayon de la zone d'une piste, apres le reglage "zones" et les indices, et celui du cercle de "dis-moi ou". Seule une
-- zone unique au lieu connu se reduit : resserrer un endroit parmi plusieurs dirait lequel est le bon.
function Coeur:rayon(a): (number, number, boolean)
    local p = self.par_code[a.p]
    local r, dernier = p.z[1].r, final(p)
    if not p.l or #p.z > 1 then
        return r, dernier, false
    end
    return math.max(r / 2 ^ (a.n + TAILLES[self.etat.reglages.zones]), math.min(r, dernier * 1.5)), dernier, true
end

-- Un indice de plus vaut-il encore le coup ? Pas si la zone devenait aussi petite que le cercle de "dis-moi ou".
function Coeur:reductible(a): boolean
    local r, dernier, seule = self:rayon(a)
    return seule and a.n < PRECISIONS and r / 2 > dernier
end

-- Ce que vaut la zone, en un mot : "large", "resserree" ou "exacte".
function Coeur:precision(a): string
    if self:est_astuce(a.g) then
        local rang = palier_astuce(a)
        return if rang > #ZONES_ASTUCE then "exacte" elseif rang > 0 then "resserree" else "large"
    end
    local _, _, seule = self:rayon(a)
    return if a.b then "exacte" elseif a.n > 0 and seule then "resserree" else "large"
end

function Coeur:cercles(a)
    local p = self.par_code[a.p]
    if p.points then
        local palier, rang = palier_astuce(a), if p.points[a.i] then a.i else 1
        local lieu = p.points[rang]
        if palier <= #ZONES_ASTUCE then
            return { decale(a.p, lieu[1], lieu[2], lieu[3], ZONES_ASTUCE[palier]) }
        end
        return { { x = lieu[1], y = lieu[2], z = lieu[3], r = EXACT } } -- un seul, voir autre_lieu
    elseif a.b then
        local t = { { x = p.l.x, y = p.l.y, z = p.l.z, r = final(p) } } -- "dis-moi ou" : au plus precis
        if #p.z > 1 then -- l'objet peut etre a un autre des endroits possibles
            for _, z in p.z do
                table.insert(t, z)
            end
        end
        return t
    end
    local r, _, seule = self:rayon(a)
    if seule and r < p.z[1].r then
        -- Reduit autour du lieu : le petit cercle reste dans le grand et contient toujours le lieu.
        local z, k = p.z[1], r / p.z[1].r
        local sol = if z.z and p.l.z then p.l.z + (z.z - p.l.z) * k else nil
        return { { x = p.l.x + (z.x - p.l.x) * k, y = p.l.y + (z.y - p.l.y) * k, z = sol, r = r } }
    end
    return p.z
end

-- L'icone au centre de la zone : ce qu'il y a a chercher. Une rumeur montre son theme, que son texte laisse deja deviner,
-- jamais la chose elle-meme.
function Coeur:icone(a): string?
    local p = self.par_code[a.p]
    if not self:est_astuce(a.g) then
        return self:regle_de(p, a.g).icone
    end
    return p.icone or (if p.sous_l_eau then "masque" else ICONES_THEMES[p.theme]) or "ici"
end

-- Le symbole d'une zone, pour l'appli : le nom de l'icone que la carte lui donne.
function Coeur:symbole(a): string
    return self:icone(a) or "inconnu"
end

-- Ceux des zones ouvertes d'un contact, chacun une fois.
function Coeur:symboles(genre: string)
    local t, vus = {}, {}
    for _, a in self:ouvertes(genre) do
        local s = self:symbole(a)
        if #self:cercles(a) > 0 and not vus[s] then
            vus[s] = true
            table.insert(t, s)
        end
    end
    return t
end

function Coeur:poser(a)
    self.monde.poser(a.p, self:cercles(a), self.genres[a.g].couleur, self:icone(a))
    if self.gps == a.p then
        self:guider(a)
    end
end

-- ---------------------------------------------------------------- GPS

-- Le cercle ou aller, le plus proche s'il y en a plusieurs, et la distance de son centre en metres si le jeu dit ou est le joueur.
function Coeur:cible(a): (any, number?)
    local cible, mieux, x, y = nil, math.huge, nil, nil
    if self.monde.position then
        x, y = self.monde.position()
    end
    for i, z in self:cercles(a) do
        local d = if a.b and i == 1 then -1 elseif x then (z.x - x) ^ 2 + (z.y - y) ^ 2 else i
        if d < mieux then
            cible, mieux = z, d
        end
    end
    return cible, if cible and x then math.sqrt((cible.x - x) ^ 2 + (cible.y - y) ^ 2) else nil
end

function Coeur:guider(a)
    local cible = self:cible(a)
    self.gps = if cible and self.monde.guider(cible.x, cible.y, cible.r) then a.p else nil
end

function Coeur:arreter_gps()
    if self.gps then
        self.gps = nil
        self.monde.guider()
    end
end

-- ---------------------------------------------------------------- choix de la piste

-- Une piste demandee par le joueur ne prend pas la place d'une piste spontanee.
function Coeur:en_cours(): number
    local n = 0
    for _, a in self.etat.actives do
        if not a.f and not a.t and not a.d and not self:est_astuce(a.g) then
            n += 1
        end
    end
    return n
end

function Coeur:compter_pistes(genre: string): number
    local n = 0
    for _, p in self.pistes[genre] or {} do
        n += if p.exclue then 0 else 1
    end
    return n
end

function Coeur:candidates(genre: string)
    -- Sans appel de fonction par piste : elles sont des centaines, et VISE compte chaque pas.
    local t, trouvees, ouvertes = {}, self.etat.trouvees, {}
    for _, a in self.etat.actives do
        ouvertes[a.p] = true
    end
    for _, p in self.pistes[genre] or {} do
        if not trouvees[p.code] and not ouvertes[p.code] and not p.exclue then
            table.insert(t, p)
        end
    end
    return t
end

function Coeur:stock(genre: string): number
    self.stocks[genre] = self.stocks[genre] or #self:candidates(genre)
    return self.stocks[genre]
end

-- Pistes de ce contact deja faites, et leur nombre en tout. Sans parcourir toute la liste : le reste est deja compte.
function Coeur:avancement(genre: string): (number, number)
    self.totaux[genre] = self.totaux[genre] or self:compter_pistes(genre)
    local n = self.totaux[genre] - self:stock(genre)
    for _, a in self.etat.actives do
        local p = self.par_code[a.p]
        if p.genre == genre and not a.f and not p.exclue then
            n -= 1
        end
    end
    return math.max(0, n), self.totaux[genre]
end

-- Une piste qui en remplace d'autres est trouvee si l'une d'elles l'etait.
function Coeur:reunir(liste)
    local trouvees = liste or self.etat.trouvees
    for _, p in self.reunions do
        for _, code in p.a do
            if trouvees[code] and not trouvees[p.code] then
                trouvees[p.code] = true
                if not liste then
                    self.stocks[p.genre], self.sale = nil, true
                end
            end
        end
    end
end

-- Les pistes a donner, sans celles que le joueur a fait remplacer, tant qu'il en reste `voulu` d'autres.
function Coeur:fraiches(genre: string, voulu: number, liste: any?)
    local candidates, ecartees, t = liste or self:candidates(genre), self.ecartees[genre], {}
    for _, p in candidates do
        if not ecartees or not ecartees[p.code] then
            table.insert(t, p)
        end
    end
    if #t >= math.min(voulu, #candidates) then
        return t
    end
    self.ecartees[genre] = nil
    return candidates
end

-- Cette piste ne sera plus proposee.
function Coeur:rayer(p)
    self.etat.trouvees[p.code] = true
    self.stocks[p.genre] = nil
    self.sale = true
end

local function plus_proche(candidates, x: number, y: number): number
    local choix, mieux = 1, math.huge
    for i, p in candidates do
        local d = (p.z[1].x - x) ^ 2 + (p.z[1].y - y) ^ 2
        if d < mieux then
            choix, mieux = i, d
        end
    end
    return choix
end

-- Les n pistes les plus proches d'un point, de la plus proche a la plus lointaine.
local function plus_proches(candidates, x: number, y: number, n: number)
    local t = {}
    for _, p in candidates do
        local d = (p.z[1].x - x) ^ 2 + (p.z[1].y - y) ^ 2
        if #t < n or d < t[#t].d then
            local i = #t + 1
            while i > 1 and t[i - 1].d > d do
                i -= 1
            end
            table.insert(t, i, { p = p, d = d })
            t[n + 1] = nil
        end
    end
    return t
end

-- Les pistes qu'un contact peut donner de lui-meme : un de ses sujets peut attendre une mission de l'histoire.
function Coeur:mures(genre: string)
    local candidates, sujets = self:candidates(genre), self.genres[genre].sujets
    if not sujets then
        return candidates
    end
    local t, prets = {}, {}
    for sujet, regles in sujets do
        prets[sujet] = self:faisable(regles)
    end
    for _, p in candidates do
        if prets[p.sujet] then
            table.insert(t, p)
        end
    end
    return t
end

-- Tire d'abord le contact, puis la piste : sinon les 387 caches ecraseraient les 6 bouteilles.
-- Le brouillard de la carte peut demander plusieurs appels : `cachees` retient ce qui est deja ecarte, `loin` les contacts
-- qui n'ont plus rien en terrain connu. Voir proposer.
function Coeur:tirer()
    local genres, listes, ailleurs = {}, {}, {}
    for genre in self.genres do
        if not self:est_astuce(genre) and not self.etat.reglages.coupes[genre] and not self:active(genre)
            and not self.commandes[genre] and self:faisable(self.genres[genre]) then
            listes[genre] = self:mures(genre)
            if #listes[genre] > 0 then
                table.insert(genres, genre)
            end
        end
    end
    table.sort(genres)
    for _, genre in genres do
        if not self.loin[genre] then
            table.insert(ailleurs, genre)
        end
    end
    if #genres > 0 and #ailleurs == 0 then
        return self:tirer_au_plus_pres(genres, listes)
    end
    genres = ailleurs
    if #genres > 1 then
        local i = table.find(genres, self.etat.dernier)
        if i then
            table.remove(genres, i)
        end
    end
    if #genres == 0 then
        return nil
    end
    local genre = genres[self.hasard(#genres)]
    local candidates = self:fraiches(genre, 1, listes[genre])
    local x, y = nil, nil
    if not self.etat.dernier and self.monde.position then
        x, y = self.monde.position()
    end
    local connue, epuise = Brouillard.lecteur(self)
    if connue then
        for i = #candidates, 1, -1 do
            if self.cachees[candidates[i].code] then
                candidates[i] = candidates[#candidates]
                table.remove(candidates)
            end
        end
    end
    local tour, essais = 0, ESSAIS
    while #candidates > 0 and essais > 0 and not (epuise and epuise()) do
        tour += 1
        local i = if x and tour <= PROCHES then plus_proche(candidates, x, y) else self.hasard(#candidates)
        local p = candidates[i]
        if connue and not connue(p.z[1].x, p.z[1].y) then
            self.cachees[p.code] = true
        elseif self.monde.trouvee(p) ~= true then
            return p
        else
            self:rayer(p) -- ramassee avant que le contact n'en parle
            essais -= 1
        end
        candidates[i] = candidates[#candidates]
        table.remove(candidates)
    end
    if connue and #candidates == 0 then
        self.loin[genre] = true
    end
    return nil
end

-- Aucun contact n'a rien en terrain connu : plutot que de se taire, donner ce qui est le plus pres du joueur, tous contacts
-- confondus.
function Coeur:tirer_au_plus_pres(genres: { string }, listes)
    self:oublier_carte()
    local x, y = nil, nil
    if self.monde.position then
        x, y = self.monde.position()
    end
    if not x then
        return nil
    end
    local toutes = {}
    for _, genre in genres do
        for _, p in self:fraiches(genre, 1, listes[genre]) do
            table.insert(toutes, p)
        end
    end
    for _, v in plus_proches(toutes, x, y, PROCHES) do
        if self.monde.trouvee(v.p) ~= true then
            return v.p
        end
        self:rayer(v.p)
    end
    return nil
end

function Coeur:oublier_carte()
    table.clear(self.loin)
    table.clear(self.cachees)
end

function Coeur:proposer()
    local p = self:tirer()
    if not p then
        self.etat.attente = if next(self.loin) or next(self.cachees) then 1 else 30 -- le tirage continue
        return
    end
    self:oublier_carte()
    self.etat.dernier = p.genre
    self.etat.attente = self:entre(Memoire.FREQUENCES[self.etat.reglages.frequence])
    self.etat.repos = self:repos()
    self:envoyer(p, false)
end

-- ---------------------------------------------------------------- premier contact

function Coeur:connu(genre: string): boolean
    if self.etat.bilans[genre] then -- deja une trouvaille ensemble, meme si la conversation a ete perdue
        return true
    end
    for _, m in self.etat.conversations[genre] or {} do
        if not PERSONNAGES[m.d] then
            return true
        end
    end
    return false
end

-- Un contact qui n'a jamais ecrit se presente d'abord ; `suite` vient quelques secondes apres.
function Coeur:presenter(genre: string, suite: (() -> ())?): boolean
    local textes = (self:suites().presente or {})[genre]
    if not textes or self:connu(genre) then
        return false
    end
    self:message(genre, { d = "contact", t = textes[self.hasard(#textes)] })
    if suite then
        self.commandes[genre], self.ecrit[genre] = true, true
        self:afficher()
        self:programmer(self:entre(PRESENTE), suite)
    end
    return true
end

-- ---------------------------------------------------------------- The Host

function Coeur:est_hote(genre: string): boolean
    return self.genres[genre] ~= nil and self.genres[genre].hote == true
end

-- etat.hote : rien tant qu'il n'a pas explique le suivi, 1 quand il attend la reponse, 2 ensuite.
-- Tout part de la conversation, a chaque tick : un jeu ferme ou une partie chargee entre deux messages ne lui fait rien
-- repeter ni oublier.
function Coeur:accueillir()
    if not self.genres.host or not self.canal or self.horloge < self.hote_suite then
        return
    end
    local e, textes, messages = self.etat, Hote.textes[self:langue()], self.etat.conversations.host or {}
    local dernier = messages[#messages]
    if e.hote then
        if dernier and PERSONNAGES[dernier.d] then -- le joueur a repondu
            self:message("host", { d = "contact", t = textes.suites[if e.reglages.suivi then "compris" else "couper"] })
        end
    elseif not self.monde.disponible() then
        return
    elseif not dernier then
        self:message("host", { d = "contact", t = textes.accueil })
        if self.suivi then
            self.hote_suite, self.ecrit.host = self.horloge + self:entre(PRESENTE), true
            self:afficher()
        end
    elseif self.suivi then -- sinon VISE est trop ancien : il en parlera apres une mise a jour
        e.hote, self.sale = if e.reglages.suivi then 1 else 2, true
        if e.hote == 1 then
            self.hote_limite = self.horloge + SILENCE
            self:message("host", { d = "contact", t = textes.suivi })
        else -- deja coupe dans les reglages : rien a demander
            self.ecrit.host = nil
            self:afficher()
        end
    end
end

function Coeur:repondre_hote(choix: string)
    local auteur, texte = self:auteur(), self:proposition("host", choix)
    self.etat.hote = 2
    self.hote_suite, self.ecrit.host = self.horloge + self:entre(FOURNIR), true
    self:message("host", { d = auteur, t = texte })
    self:evenement("reglage", "suivi", choix == "compris")
end

-- Rien ne va dans une sauvegarde avant que The Host ait prevenu et que le joueur ait eu le temps de refuser.
function Coeur:suivi_permis(): boolean
    local e = self.etat
    return e.reglages.suivi and (not self.genres.host or e.hote == 2 or (e.hote == 1 and self.horloge >= self.hote_limite))
end

-- Avec "Sur demande", personne n'envoie de piste de lui-meme : un nouveau contact vient seulement se presenter.
function Coeur:inconnus(): { string }
    local genres, textes = {}, self:suites().presente or {}
    for genre in self.genres do
        if not self:est_astuce(genre) and not self.etat.reglages.coupes[genre] and textes[genre] and not self:connu(genre)
            and self:stock(genre) > 0 and self:faisable(self.genres[genre]) then
            table.insert(genres, genre)
        end
    end
    table.sort(genres)
    return genres
end

function Coeur:rencontrer()
    self.etat.attente = self:entre(Memoire.FREQUENCES.rare)
    local genres = self:inconnus()
    local genre = genres[self.hasard(math.max(1, #genres))]
    if genre and self:presenter(genre) then
        self:acquiescer(genre, "enchante")
    end
end

-- Entre le choix d'une piste et son envoi, le joueur a pu couper le contact, et le jeu la donner pour trouvee.
function Coeur:envoyable(p): boolean
    return not self.etat.reglages.coupes[p.genre] and not self.etat.trouvees[p.code] and not self:active_de(p.code)
end

function Coeur:envoyer(p, demandee: boolean, serie: string?, neuf: boolean?, numero: number?)
    local presente = self:presenter(p.genre, function()
        self.commandes[p.genre], self.ecrit[p.genre] = nil, nil
        if self:envoyable(p) then
            self:envoyer(p, demandee, serie, true, numero)
        else
            self:afficher()
        end
    end)
    if presente then
        return
    end
    local a = { p = p.code, g = p.genre, n = 0, b = false, t = false, f = false, d = demandee, k = numero or self:numero(p.genre), q = self:auteur(),
        u = self:compte_sur(p) }
    table.insert(self.etat.actives, a)
    self.stocks[p.genre] = nil
    self:poser(a)
    self:message(p.genre, { d = "contact", p = p.code, s = serie })
    if Texte.question(self:indice(p.code, p.genre) or "") then
        self:acquiescer(p.genre, "accepte")
    elseif neuf then
        self:acquiescer(p.genre, "enchante")
    end
end

-- Le contact a demande quelque chose, ou vient de se presenter : le personnage repond un mot, sauf si la conversation
-- a continue sans cela. `quoi` : accepte, enchante ou mefiant, voir suites_fr.luau.
function Coeur:acquiescer(genre: string, quoi: string)
    local messages = self.etat.conversations[genre]
    local dernier = messages[#messages]
    self:programmer(self:entre(ACCEPTE), function()
        local voix, a = self:suites()[quoi], if dernier.p then self:active_de(dernier.p) else nil
        if voix and messages[#messages] == dernier and (not dernier.p or (a and not a.f)) then
            local auteur = self:auteur()
            self:ecrire_seul(genre, auteur, self:phrase(auteur .. ":" .. quoi, { entieres = voix[auteur] }))
        end
    end)
end

-- Un message que le personnage envoie de lui-meme, sans sortir le telephone.
function Coeur:ecrire_seul(genre: string, auteur: string, texte: string)
    if self.canal then
        self:appeler("envoi", auteur, if self.canal.limites.emojis then texte else Texte.sans_emojis(texte))
    end
    self:message(genre, { d = auteur, t = texte })
end

-- ---------------------------------------------------------------- pistes demandees par le joueur

-- Raye ce que le jeu dit deja trouve, meme avant l'installation du mod.
function Coeur:verifier(genre: string)
    for _, p in self:candidates(genre) do
        if self.monde.trouvee(p) == true then
            self:rayer(p)
        end
    end
end

-- Une piste au hasard parmi les plus proches du joueur, puis ses voisines : de quoi faire un tour.
function Coeur:reserver(genre: string, voulu: number)
    self:verifier(genre)
    local candidates = self:fraiches(genre, voulu)
    if #candidates == 0 then
        return {}
    end
    local x, y = nil, nil
    if self.monde.position then
        x, y = self.monde.position()
    end
    local connue = Brouillard.lecteur(self)
    local premiere = candidates[self.hasard(#candidates)]
    if x then
        local proches = plus_proches(candidates, x, y, if connue then VOISINES else CHOISIES)
        if connue then -- une demande n'est jamais refusee : sans rien en terrain connu, la plus proche
            local t = {}
            for _, v in proches do
                if #t < CHOISIES and connue(v.p.z[1].x, v.p.z[1].y) then
                    table.insert(t, v)
                end
            end
            proches = if #t > 0 then t else { proches[1] }
        end
        premiere = proches[self.hasard(#proches)].p
    end
    local t, inconnues = {}, {}
    for _, v in plus_proches(candidates, premiere.z[1].x, premiere.z[1].y, if connue and voulu > 1 then CHOISIES else voulu) do
        if v.p == premiere or not connue or connue(v.p.z[1].x, v.p.z[1].y) then
            table.insert(t, v.p)
        else
            table.insert(inconnues, v.p)
        end
    end
    table.move(inconnues, 1, #inconnues, #t + 1, t)
    for i = #t, voulu + 1, -1 do
        t[i] = nil
    end
    return t
end

function Coeur:demander(genre: string, choix: string)
    local texte = self:proposition(genre, choix)
    self.propositions[genre] = nil
    self.commandes[genre], self.ecrit[genre] = true, true
    self:message(genre, { d = self:auteur(), t = self:couper(texte, self:auteur()) })
    self:programmer(self:entre(FOURNIR), function()
        self:fournir(genre, if choix == "lot" then LOT else 1, texte)
    end)
end

-- "Une autre" annule et remplace. L'ancienne zone ne s'en va qu'a l'arrivee de la nouvelle, et sa piste retourne dans
-- le carnet du contact, qui pourra la reproposer un autre jour.
function Coeur:changer(a)
    local genre, auteur, texte, zone = a.g, self:auteur(), self:proposition(a.g, "autre", a), self:nom_zone(a)
    self.commandes[genre], self.ecrit[genre] = true, true
    self:message(genre, { d = auteur, t = self:couper(texte, auteur) })
    self:programmer(self:entre(FOURNIR), function()
        self:fournir(genre, 1, texte, a, zone)
    end)
end

function Coeur:ecarter(a)
    if a.f or not self:active_de(a.p) then
        return -- trouvee entre-temps : sa conclusion suit son cours
    end
    if self.gps == a.p then
        self:arreter_gps()
    end
    self.monde.retirer(a.p)
    self:oublier(a)
    local genre = self.par_code[a.p].genre -- celui qui pourrait la reproposer
    self.ecartees[genre] = self.ecartees[genre] or {}
    self.ecartees[genre][a.p] = true
end

-- Le contact annonce ce qu'il donne, surtout quand son carnet se vide, puis envoie les pistes une a une.
-- `ancienne` : la piste a remplacer, et `zone` son nom s'il y en a plusieurs.
function Coeur:fournir(genre: string, voulu: number, demande: string, ancienne: any, zone: string?)
    local presente = self:presenter(genre, function()
        self:fournir(genre, voulu, demande, ancienne, zone)
    end)
    if presente then
        return
    elseif self.etat.reglages.coupes[genre] then
        self.commandes[genre], self.ecrit[genre] = nil, nil
        self:afficher()
        return
    end
    local liste = self:reserver(genre, voulu)
    local reste = self:stock(genre) - #liste
    local quoi = if #liste == 0 then "epuise"
        elseif ancienne then "autre"
        elseif reste == 0 then (if #liste == 1 then "derniere" else "fond")
        elseif voulu > 1 then "lot" else nil
    self.etat.attente = math.max(self.etat.attente, SERVI) -- le joueur a de quoi faire
    self.commandes[genre] = #liste > 0 or nil
    if quoi then -- "une journee entiere ?" ne repond qu'a quelqu'un qui a parle de sa journee
        local jour = self:suites().jour or {}
        local texte = (if zone then zone .. " : " else "") .. self:dire(genre, quoi, #liste, not Texte.contient(demande, jour))
        if zone and #liste > 0 then -- plusieurs zones ouvertes : dire laquelle change, et que les autres restent
            texte ..= "\n" .. (string.gsub(self.phrases(self:langue()).interface.remplace_n, "{n}", tostring(ancienne.k or 1)))
        end
        self:message(genre, { d = "contact", t = texte })
    end
    for i, p in liste do
        self:programmer((if quoi then i else i - 1) * SUIVANTE, function()
            self.commandes[genre] = i < #liste or nil
            if self:envoyable(p) then
                local choisie = ancienne ~= nil and self.choisies[genre] == ancienne.p
                if ancienne then
                    self:ecarter(ancienne)
                end
                -- Une piste de remplacement compte comme celle qu'elle remplace dans "Pistes en meme temps".
                self:envoyer(p, ancienne == nil or ancienne.d == true,
                    if #liste == 1 then nil elseif i == 1 then "debut" elseif i == #liste then "fin" else "milieu",
                    nil, if ancienne then ancienne.k else nil) -- la nouvelle zone garde le numero de l'ancienne
                if choisie then
                    self.choisies[genre] = p.code -- on parlait de cette zone : on parle de la nouvelle
                end
            end
            if i == #liste then
                self.ecrit[genre] = nil
                self:viser()
                self:afficher()
            end
        end)
    end
    if #liste == 0 then
        self:afficher()
    end
end

-- Avec des pistes frequentes, un repos de 20 minutes ne laisserait jamais passer une astuce.
function Coeur:repos(): number
    local bornes = Memoire.FREQUENCES[self.etat.reglages.frequence]
    return if bornes then math.min(REPOS, bornes[1]) else REPOS
end

-- ---------------------------------------------------------------- astuces

-- La prochaine astuce a raconter, a `portee` metres du joueur au plus. Avec `garder`, simplement la plus proche de celles
-- qu'il accepte.
function Coeur:astuce_proche(portee: number, garder: ((any, number) -> boolean)?)
    if not self.monde.position then
        return nil
    end
    local x, y = self.monde.position()
    if not x then
        return nil
    end
    -- Une rumeur nait pres du joueur : le brouillard ne compte que s'il ne veut rien au-dela du terrain connu.
    local connue = if not garder and self.etat.reglages.carte == "decouvertes" then Brouillard.lecteur(self) else nil
    local piste, rang, ordre, mieux = nil, 1, math.huge, math.huge
    for genre in self.genres do
        if self:est_astuce(genre) then
            -- Chacun son tour : celui qui a parle il y a le plus longtemps passe avant le plus proche.
            local tour = table.find(self.etat.tour, genre) or 0
            local p, i, d = self:lieu_a_dire(genre, x, y, portee, garder or function(p, d, lieu)
                return self:racontable(p) and not (p.secret and d < DEJA_LA * DEJA_LA) and (not connue or connue(lieu[1], lieu[2]))
            end)
            if garder then
                tour = 0 -- on cherche un lieu, pas un contact
            end
            if p and (tour < ordre or (tour == ordre and d < mieux)) then
                piste, rang, ordre, mieux = p, i, tour, d
            end
        end
    end
    return piste, rang
end

function Coeur:lieu_a_dire(genre: string, x: number, y: number, portee: number, garder: (any, number, any) -> boolean)
    local mieux, piste, rang = portee * portee, nil, 1
    for _, p in self.pistes[genre] or {} do
        for i, lieu in p.points do
            local d = (lieu[1] - x) ^ 2 + (lieu[2] - y) ^ 2
            if d <= mieux and garder(p, d, lieu) then
                mieux, piste, rang = d, p, i
            end
        end
    end
    return piste, rang, mieux
end

-- Un contact ne passe a la rumeur suivante qu'une fois la precedente faite, ou dite faite par le joueur : elle n'est
-- racontee qu'une fois, la remplacer la ferait perdre.
function Coeur:racontable(p): boolean
    return not self:active(p.genre) and not self.etat.trouvees[p.code] and not self.etat.reglages.coupes[p.genre]
        and not (p.epave and self.tresors_finis)
        and self:faisable(p)
        and self.monde.trouvee(p) ~= true
end

-- Certaines choses n'existent qu'une fois l'histoire assez avancee (p.apres, d'une piste ou de tout un contact) : en parler avant enverrait le joueur pour rien.
-- Si le jeu ne dit pas ou en est l'histoire, on en parle quand meme : mieux vaut trop tot que jamais.
function Coeur:faisable(p): boolean
    return not p.apres or not self.monde.finie or self.monde.finie(p.apres) ~= false
end

function Coeur:raconter(): boolean
    local p, rang = self:astuce_proche(PORTEE)
    if not p then
        return false
    end
    local tour = self.etat.tour
    local ancien = table.find(tour, p.genre)
    if ancien then
        table.remove(tour, ancien)
    end
    table.insert(tour, p.genre)
    self.etat.attente_astuce = self:entre(Memoire.ASTUCES[self.etat.reglages.astuces])
    self.etat.attente = math.max(self.etat.attente, self:repos())
    local presente = self:presenter(p.genre, function()
        self.commandes[p.genre], self.ecrit[p.genre] = nil, nil
        if self:racontable(p) then
            self:rapporter(p, rang)
            self:acquiescer(p.genre, "mefiant")
        else
            self:afficher()
        end
    end)
    if not presente then
        self:rapporter(p, rang)
    end
    return true
end

function Coeur:rapporter(p, rang: number)
    local code = p.code
    self:rayer(p) -- chaque rumeur n'est racontee qu'une fois
    local a = { p = code, g = p.genre, i = rang, n = 0, b = false, t = false, f = false, q = self:auteur() }
    table.insert(self.etat.actives, a)
    self:poser(a)
    self:message(p.genre, { d = "contact", p = code })
end

-- Le joueur vient de vivre cette rumeur : elle ne sera plus racontee, et si elle est en cours, elle se conclut au calme.
function Coeur:vivre(p)
    local a = self:active(p.genre)
    if not self.etat.trouvees[p.code] then
        self:rayer(p)
    end
    if a and a.p == p.code and not a.f and not a.m then
        a.m = true
        self.sale = true
    end
end

-- Certaines choses n'arrivent qu'a certaines heures du jeu : p.heures = { de, a }, `a` non compris.
function Coeur:a_l_heure(p): boolean
    local h = heure(self.monde.horloge())
    if not p.heures or not h then
        return true
    end
    local de, a = p.heures[1], p.heures[2]
    return if de < a then h >= de and h < a else h >= de or h < a
end

-- Le joueur a-t-il ce lieu secret sous les yeux ? Second resultat : le jeu ne sait pas le dire, il faudra un arret sur place.
-- Le lieu est connu a quelques metres pres, et sa hauteur rarement : on regarde une boule, plus grosse pour ce qui est perche.
function Coeur:sous_les_yeux(p, x: number, y: number, z: number?): (boolean, boolean)
    if not self:a_l_heure(p) then
        return false, false
    end
    local lieu = p.points[1]
    local d = math.sqrt((lieu[1] - x) ^ 2 + (lieu[2] - y) ^ 2)
    if p.route then
        return d <= SUR_PLACE, false -- celui-la se decouvre en roulant
    end
    local a_bord = self.monde.en_vehicule ~= nil and self.monde.en_vehicule()
    if p.sous_l_eau then
        return d <= SUR_PLACE and not a_bord and (not z or z <= PLONGE), false -- profondeur inconnue : y plonger suffit
    end
    local vu = nil
    if self.monde.visible then
        if d <= APPROCHE then
            local rayon = if p.theme == "hauteur" then 7 else 2
            vu = self.monde.visible(lieu[1], lieu[2], p.h or (lieu[3] or 0) + rayon, rayon)
        else
            self.monde.visible()
        end
    end
    -- Sur un toit, a la hauteur inconnue, on regarde parfois sous la chose : y etre monte et s'arreter suffit.
    local perche = p.theme == "hauteur" and z ~= nil and z >= (lieu[3] or 0) + PERCHE
    if vu == nil or (perche and not vu) then
        return d <= SUR_PLACE and not a_bord, true
    end
    return vu and d <= EN_VUE and not a_bord, false
end

-- Un tresor de plus : l'epave est celle ou se trouve le joueur. Un lieu secret : l'avoir sous les yeux deux regards de suite.
-- Passer a cote en voiture ne compte pas.
function Coeur:reperer_lieux()
    if self.monde.tresors then
        local n, total = self.monde.tresors()
        local avant = self.comptes.epaves -- oublie, comme les autres comptes, quand une autre partie est chargee
        self.comptes.epaves = n
        self.tresors_finis = n ~= nil and n >= total
        local a = self:active("odette")
        if self.tresors_finis and a and self.par_code[a.p].epave then
            self:vivre(self.par_code[a.p]) -- tout est pris, celui de cette epave aussi
        elseif n and avant and n > avant and n <= avant + 2 then
            local p = self:astuce_proche(A_BORD, function(p)
                return p.epave == true
            end)
            if p then
                self:vivre(p)
            end
        end
    end
    local vu, avant, regarde, x, y, z = nil, self.lieu_vu, false, nil, nil, nil
    if self.monde.position then
        x, y, z = self.monde.position()
    end
    for _, a in self.etat.actives do
        local p = self.par_code[a.p]
        if x and p.secret and not a.f and not a.m then
            regarde = true
            local oui, arret = self:sous_les_yeux(p, x, y, z)
            if oui then
                vu = { p = p, x = x, y = y, arret = arret }
            end
        end
    end
    if not regarde and self.monde.visible then
        self.monde.visible()
    end
    if vu and avant and avant.p == vu.p and (not vu.arret or (vu.x - avant.x) ^ 2 + (vu.y - avant.y) ^ 2 <= IMMOBILE * IMMOBILE) then
        self:vivre(vu.p)
    end
    self.lieu_vu = vu
end

function Coeur:missions_comptees(): boolean
    return self.monde.missions_comptees ~= nil and self.monde.missions_comptees()
end

-- Le jeu ne tient un compteur que pour certaines missions annexes. En lancer une a un point de depart en tient lieu :
-- la rumeur devient inutile, et si elle etait en cours, la conclusion part une fois le calme revenu.
function Coeur:reperer_mission()
    local avant = self.etait_en_mission
    self.etait_en_mission = self.monde.en_mission ~= nil and self.monde.en_mission()
    if self.etait_en_mission and avant == false then -- au depart seulement : une mission peut passer devant un autre lieu
        -- Une banque ou une epave ne lance pas de mission. Et quand le jeu compte celle de la rumeur, lui seul decide : plusieurs
        -- missions partent du meme motel, une autre la rayait avant que le contact n'en parle.
        local comptees = self:missions_comptees()
        local function possible(p): boolean
            return p.theme == nil and not (p.m and comptees) and self:a_l_heure(p)
                and (self:faisable(p) or self:active_de(p.code) ~= nil) -- pas encore ouverte : c'est une autre mission
        end
        -- Une rumeur de nuit que le joueur suit, sans compteur : son depart n'est connu qu'a peu pres, on regarde plus loin.
        -- Seulement elles : l'heure et l'endroit reunis disent deja que ce n'est pas une autre mission.
        local p = self:astuce_proche(LANCEE, possible) or self:astuce_proche(LANCEE_SUIVIE, function(p)
            return p.m == nil and p.heures ~= nil and possible(p) and self:active_de(p.code) ~= nil
        end)
        if p then
            self.journal(`rumeur {p.code} : mission lancee tout pres, {self.monde.horloge() or "?"}`)
            self:vivre(p)
        end
    end
    for _, a in table.clone(self.etat.actives) do
        if a.m and not a.f and self.monde.disponible() then
            self:marquer_trouvee(a, false)
        end
    end
end

-- ---------------------------------------------------------------- suite d'une piste

-- Le jeu dit que ce lieu est trouve. Vaut aussi pour un lieu dont aucun contact n'a encore parle.
function Coeur:reconnaitre(p)
    local a = self:active_de(p.code)
    if a then
        self:marquer_trouvee(a, false)
    else
        self:rayer(p)
        self:afficher()
    end
end

-- Le lieu pas encore trouve le plus proche d'un point, parmi ceux que `garder` accepte. `portee(p)` en metres.
function Coeur:lieu_proche(genre: string, x: number, y: number, portee: (any) -> number, garder: ((any) -> boolean)?)
    local mieux, piste = math.huge, nil
    local function voir(p)
        if p.l and not self.etat.trouvees[p.code] and (not garder or garder(p)) then
            local d = (p.l.x - x) ^ 2 + (p.l.y - y) ^ 2
            if d < mieux and d <= portee(p) ^ 2 then
                mieux, piste = d, p
            end
        end
    end
    for _, p in self.pistes[genre] or {} do
        voir(p)
    end
    return piste, mieux
end

local function fixe(n: number)
    return function()
        return n
    end
end

-- Le compteur vient-il de monter pour un objet que le jeu donne aussi par son numero ? Alors son voisin n'y est pour rien.
function Coeur:expliquee(genre: string, x: number, y: number, rayon: number, sujet: string?): boolean
    local cle = cle_de(genre, sujet)
    local prise = self.prises[cle]
    self.prises[cle] = nil
    if prise and self.horloge - prise <= 2 * DETECTION then
        return true
    end
    local p = self:lieu_proche(genre, x, y, fixe(rayon), function(p)
        return p.sujet == sujet and (p.o ~= nil or p.k ~= nil) and self.monde.trouvee(p) == true
    end)
    if p then
        self:reconnaitre(p)
    end
    return p ~= nil
end

-- Un compteur du jeu vient de monter : c'est le lieu le plus proche du joueur.
function Coeur:compter()
    local x, y = nil, nil
    if self.monde.position then
        x, y = self.monde.position()
    end
    for _, r in self.regles do
        local genre, reglage, n, saut = r.genre, r.reglage, nil, 1
        local function du_sujet(p): boolean
            return p.sujet == r.sujet
        end
        if reglage.compteurs and self.monde.compte then
            n = self.monde.compte(reglage.compteurs)
        elseif reglage.statistique and self.monde.statistique then
            n = self.monde.statistique(reglage.statistique)
        elseif reglage.armes and self.monde.armes and x and self:lieu_proche(genre, x, y, fixe(PRES_ARMES), du_sujet) then
            n, saut = self.monde.armes(), 2 -- une arme neuve peut compter comme arme et comme version
        end
        local avant = self.comptes[r.cle]
        self.comptes[r.cle] = n
        if n and avant and n > avant and n <= avant + saut and x then
            local rayon = reglage.rayon or RAMASSE
            local p = if self:expliquee(genre, x, y, rayon, r.sujet) then nil else self:lieu_proche(genre, x, y, fixe(rayon), du_sujet)
            if p and not p.o and not p.k then -- avec un numero, le jeu repond lui-meme
                self:reconnaitre(p)
            end
        end
    end
end

-- Le joueur a pris une carte que personne ne lui a indiquee : posee ailleurs, ou sortie d'une boite. Le jeu compte par serie.
-- On attend un passage de plus : si c'etait celle d'une zone ouverte, la conclusion habituelle part et suffit.
function Coeur:reperer_surprises()
    local serie = nil
    for _, f in if self.monde.compte then self.familles_surprises else {} do
        local cle, n = "surprise:" .. f, self.monde.compte({ f })
        local avant = self.comptes[cle]
        self.comptes[cle] = n
        if n and avant and n > avant and n <= avant + 3 then -- davantage : une autre partie
            serie = f
        end
    end
    if serie then
        self.surprise = { quand = self.horloge, serie = serie, a_rayer = table.clone(self.regles_surprises) }
        return
    end
    local s = self.surprise
    if not s then
        return
    elseif #s.a_rayer > 0 then -- un contact par passage, comme au chargement
        if #s.a_rayer == #self.regles_surprises then
            for _, r in self.regles_surprises do
                if s.quand - (self.prises[r.cle] or -math.huge) <= 2 * DETECTION then
                    self.surprise = nil
                    return
                end
            end
            local x, y = nil, nil
            if self.monde.position then
                x, y = self.monde.position()
            end
            self.journal(`carte prise sans indication : serie {string.format("%08X", s.serie)}, en {math.floor(x or 0)}, {math.floor(y or 0)}`)
        end
        local r = table.remove(s.a_rayer)
        self:controler_sujet(r.genre, r.sujet) -- si un contact la connaissait, il ne la proposera plus
    elseif self.horloge - s.quand > SURPRISE.attente or self.horloge < (self.surprise_dite or 0) then
        self.surprise = nil
    elseif self.canal and self.monde.disponible() then
        self:raconter_surprise()
    end
end

-- Le personnage en parle a un contact qu'il connait deja, de preference celui dont il suit une zone.
function Coeur:raconter_surprise()
    local reglages, suites = self.etat.reglages, self:suites()
    local genre, mieux = nil, -1
    for _, r in if reglages.frequence == "pause" or not suites.surprise then {} else self.regles_surprises do
        local ouvertes = #self:ouvertes(r.genre)
        if ouvertes > mieux and not reglages.coupes[r.genre] and self:connu(r.genre) and (suites[r.genre] or {}).surprise then
            genre, mieux = r.genre, ouvertes
        end
    end
    if genre and (self.ecrit[genre] or self.commandes[genre]) then
        return -- une chose a la fois
    end
    self.surprise = nil
    if not genre then
        return
    end
    self.surprise_dite = self.horloge + SURPRISE.ecart
    local auteur = self:auteur()
    if reglages.geste then
        self.monde.geste(auteur)
    end
    self.ecrit[genre] = true
    self:ecrire_seul(genre, auteur, self:phrase(auteur .. ":surprise", { entieres = suites.surprise[auteur] }))
    self:programmer(self:entre(REACTION), function()
        local voix = (self:suites()[genre] or {}).surprise
        local cas = if #self:ouvertes(genre) > 0 then "zone" else "seule"
        self:message(genre, { d = "contact", t = self:phrase("contact:surprise:" .. genre .. cas, { entieres = voix[cas] }) })
    end)
end

-- Le joueur vient de prendre un vehicule du bon modele la ou un contact en signale un.
function Coeur:reperer_vehicule()
    local m = if self.monde.monte then self.monde.monte() else nil
    if not m or m.n == self.vehicule_vu then
        return
    end
    self.vehicule_vu = m.n
    for _, r in self.regles do
        if r.reglage.modeles then
            local p = self:lieu_proche(r.genre, m.x, m.y, fixe(PRES_VEHICULE), function(p)
                return p.sujet == r.sujet and p.v ~= nil and table.find(p.v, m.modele) ~= nil
            end)
            if p then
                self:reconnaitre(p)
            end
        end
    end
end

-- Une boite, une caisse ou un coffre vient d'etre vide a la main.
function Coeur:reperer_fouilles()
    for _, f in if self.monde.fouilles then self.monde.fouilles() else {} do
        local piste, mieux = nil, math.huge
        for _, r in self.regles do
            if r.reglage.fouille then
                local p, d = self:lieu_proche(r.genre, f.x, f.y, function(p)
                    return if p.l.batiment then PRES_BATIMENT else PRES_FOUILLE
                end, function(p)
                    return p.sujet == r.sujet
                end)
                if p and d < mieux then
                    piste, mieux = p, d
                end
            end
        end
        if piste then
            self:reconnaitre(piste)
        end
    end
end

-- Les endroits ou la chose peut etre, le rayon ou le joueur a pu la voir, et celui ou il a pu la prendre.
function Coeur:lieux_de(a)
    local p = self.par_code[a.p]
    if p.points then -- une rumeur : "trouve" n'y depend pas du passage, seulement la question du contact
        local t = {} -- la rencontre peut etre a n'importe lequel des departs
        for _, lieu in p.points do
            table.insert(t, { x = lieu[1], y = lieu[2] })
        end
        return t, LANCEE, LANCEE
    elseif p.l then
        return { p.l }, (p.l.r or 0) + DEVANT, final(p) + PRENDRE
    end
    return p.z or {}, ENTREE, -math.huge -- endroit inconnu : rien ne dit qu'il a pu la prendre
end

-- Note les passages du joueur. v : assez pres pour voir la chose. Entrer dans la zone ne suffit pas : "Je l'ai" serait
-- propose a un joueur qui n'a encore rien vu. y : assez pres pour la prendre. s : et il s'y est arrete, a pied.
function Coeur:reperer_passage()
    if not self.monde.position then
        return
    end
    local x, y = self.monde.position()
    if not x then
        return
    end
    local a_pied = not self.monde.a_pied or self.monde.a_pied()
    for _, a in self.etat.actives do
        if a.s then
            continue
        end
        local lieux, voir, prendre = self:lieux_de(a)
        local vue, pres = false, false
        for _, z in lieux do
            local d = math.sqrt((z.x - x) ^ 2 + (z.y - y) ^ 2) - (if self.par_code[a.p].l then 0 else z.r or 0)
            vue, pres = vue or d <= voir, pres or d <= prendre
        end
        self.arrets[a.p] = if pres and a_pied then (self.arrets[a.p] or 0) + 1 else nil
        local arrete = (self.arrets[a.p] or 0) >= ARRET
        if (vue and not a.v) or (pres and not a.y) or arrete then
            local neuve = vue and not a.v
            a.v, a.y, a.s = a.v or vue, a.y or pres, arrete
            self.sale = true
            if neuve then
                if self:est_astuce(a.g) then -- pour savoir, au retour d'une partie, ce que le jeu a dit ensuite
                    self.journal(`rumeur {a.p} : le joueur passe sur place, {self.monde.horloge() or "?"}`)
                end
                self:afficher()
            end
        end
    end
end

-- Le joueur a mis cette zone sur le GPS et la parcourt depuis un moment : le contact demande ou il en est, une seule fois.
-- Il ne sait pas ce que le joueur cherche vraiment, donc il n'affirme rien.
function Coeur:prendre_des_nouvelles()
    if not self.monde.position or (self.monde.a_pied and not self.monde.a_pied()) then
        return
    end
    local x, y = self.monde.position()
    for _, a in table.clone(self.etat.actives) do
        local duree = self.recherches[a.p]
        if not x or not duree or a.f or a.j then
            continue
        end
        for _, z in self:cercles(a) do
            if (z.x - x) ^ 2 + (z.y - y) ^ 2 <= math.max(z.r, EN_VUE) ^ 2 then
                duree += DETECTION
                self.recherches[a.p] = duree
                break
            end
        end
        if duree >= CHERCHE and self.canal and self.etat.reglages.frequence ~= "pause" and not self.etat.reglages.coupes[a.g]
            and not self.ecrit[a.g] and not self.commandes[a.g] and not a.w and self.monde.disponible() then
            a.j, self.recherches[a.p] = true, nil
            local _, contact = self:contact(a.g)
            local zone = self:nom_zone(a)
            local texte = if self:est_astuce(a.g) then self:phrase(a.g .. ":nouvelles", { entieres = contact.nouvelles })
                else self:phrase("contact:nouvelles", self:phrases_communes(a.g).nouvelles)
            self:message(a.g, { d = "contact", t = (if zone then zone .. " : " else "") .. texte })
            return -- un contact a la fois
        end
    end
end

function Coeur:oublier(a)
    local i = table.find(self.etat.actives, a)
    if i then
        table.remove(self.etat.actives, i)
    end
    if SECTEURS[a.p] and plusieurs_quartiers(SECTEURS[a.p]) then
        Memoire.noter_endroit(self.etat, a.p, a.i or 1) -- pour la carte qui reste, voir zone_finie
    end
    self.propositions[a.p], self.arrets[a.p], self.recherches[a.p], self.montres[a.p] = nil, nil, nil, nil
    self.stocks[a.g], self.stocks[self.par_code[a.p].genre] = nil, nil -- elle a pu changer de contact
    self.sale = true
end

function Coeur:marquer_trouvee(a, a_la_main: boolean)
    if a_la_main and self:compte_sur(self.par_code[a.p]) then
        self.etat.mains ..= a.p -- a revoir au prochain chargement, voir controler
    end
    a.f = true
    self:rayer(self.par_code[a.p])
    if self.gps == a.p then
        self:arreter_gps()
    end
    self.monde.retirer(a.p)
    self.ecrit[a.g] = a_la_main or self.ecrit[a.g] -- un deuxieme appui ne doit pas clore une autre zone
    self:viser()
    self:afficher() -- la carte et les reponses de cette zone s'en vont tout de suite
    self:programmer(if a_la_main then 0 else self:entre(REPONSE), function()
        self:repondre(a, not a_la_main)
    end)
end

-- Le compte du jeu, pour les sujets dont chaque piste y entre a coup sur : lui seul sait si la chose est prise.
function Coeur:compte_sur(p): number?
    local reglage = self:regle_de(p)
    if reglage.statistique then
        return if self.monde.statistique then self.monde.statistique(reglage.statistique) else nil
    end
    return if reglage.total and self.monde.compte then self.monde.compte(reglage.compteurs) else nil
end

-- Le joueur dit "trouve" : le contact le croit ("oui"), sait que c'est faux ("non") ou n'en est pas sur ("doute").
-- Il ne dit jamais non deux fois : la chose a pu etre prise avant sa piste, ou le lieu etre faux.
function Coeur:juger(a): string
    local p = self.par_code[a.p]
    if not self.monde.position or a.m then
        return "oui"
    end
    local n = if p.points then nil else self:compte_sur(p)
    local rien = n ~= nil and n > 0 and n == a.u -- le jeu n'a rien compte depuis que la piste est ouverte
    if a.s and not rien then
        return "oui"
    end
    local vague = not p.l or p.l.batiment or (p.l.r or 0) > EXACT or #p.z > 1
    return if a.e or vague or (a.y and not rien) then "doute" else "non"
end

-- Un mot du contact sur une piste restee ouverte. `apres` : ce qui change quand il arrive.
function Coeur:reprendre_piste(a, dit: string, reponse: () -> string, apres: (() -> ())?)
    local genre, auteur, zone = a.g, self:auteur(), self:nom_zone(a)
    self.propositions[a.p] = nil -- la prochaine fois, ce sera dit autrement
    self.ecrit[genre] = true
    self:message(genre, { d = auteur, t = self:couper(dit, auteur) })
    self:programmer(self:entre(FOURNIR), function()
        if self:active_de(a.p) ~= a then
            self.ecrit[genre] = nil
            self:afficher()
        elseif not a.f then -- sinon le jeu vient de la voir prise : la conclusion part deja
            if apres then
                apres()
            end
            self:message(genre, { d = "contact", t = (if zone then zone .. " : " else "") .. reponse() })
        end
    end)
end

-- "Trouve", mais le contact sait que non, ou pose la question. La zone reste, rien n'est compte.
function Coeur:contester(a, verdict: string)
    a.e = a.e or verdict == "non"
    self:reprendre_piste(a, self:proposition(a.g, "trouve", a), function()
        local _, contact = self:contact(a.g)
        local voix = self:phrases_communes(a.g)
        if self:est_astuce(a.g) then
            return self:phrase(a.g .. ":doute", { entieres = contact.doute })
        elseif verdict == "doute" and not self:regle_de(self.par_code[a.p]).sur_place then -- une chose qu'on peut avoir sur soi
            return self:phrase("contact:doute_objet", voix.doute_objet)
        end
        return self:phrase("contact:" .. verdict, voix[verdict])
    end, function()
        a.w = verdict == "doute"
        self.sale = true
    end)
end

-- "Tu l'as sur toi ?" "Euh, non."
function Coeur:dementir(a)
    local dit = self:proposition(a.g, "erreur", a)
    a.w = false
    self:reprendre_piste(a, dit, function()
        local _, contact = self:contact(a.g)
        return if self:est_astuce(a.g) then self:phrase(a.g .. ":erreur", { entieres = contact.erreur }) else self:dire(a.g, "erreur")
    end)
end

-- ---------------------------------------------------------------- controle au chargement

function Coeur:racontee(p): boolean
    for _, m in self.etat.conversations[p.genre] or {} do
        if m.p == p.code or m.r == p.code then
            return true
        end
    end
    return false
end

-- Compare notre liste a ce que le jeu sait de cette partie, un contact a la fois. Objet par objet quand il repond pour
-- chacun ; sinon par le compte : s'il en a moins que nous, les dernieres dites a la main s'en vont. Une piste retiree
-- retourne chez le contact, qui pourra la reproposer. Rien n'est dit au joueur.
function Coeur:controler(genre: string)
    for _, r in self.regles do
        if r.genre == genre then
            self:controler_sujet(genre, r.sujet)
        end
    end
end

function Coeur:controler_sujet(genre: string, sujet: string?)
    local trouvees, retirees, ajoutees, notees = self.etat.trouvees, 0, 0, 0 -- notees : celles que le compte doit couvrir
    for _, p in self.pistes[genre] or {} do
        if p.sujet ~= sujet or self:active_de(p.code) then
            continue
        elseif p.points then -- rayee des qu'elle est racontee ; jusqu'a la 0.17.1, une autre mission pouvait la rayer avant
            if p.m and trouvees[p.code] and self:missions_comptees() and self.monde.trouvee(p) ~= true and not self:racontee(p) then
                retirees += 1
                trouvees[p.code] = nil
            end
        elseif p.o then
            local prise = self.monde.trouvee(p)
            notees += if prise == true then 1 else 0 -- le compte de la famille la contient aussi
            if prise == true and not trouvees[p.code] then
                ajoutees += 1
                self:rayer(p)
            elseif prise == false and trouvees[p.code] then
                retirees += 1
                trouvees[p.code] = nil
            end
        elseif trouvees[p.code] then
            notees += 1
        end
    end
    local n, mains = self:compte_sur({ genre = genre, sujet = sujet }), self.etat.mains
    for i = #mains - Memoire.CODE + 1, 1, -Memoire.CODE do
        local code = string.sub(mains, i, i + Memoire.CODE - 1)
        local p = self.par_code[code]
        if not n or n <= 0 or notees <= n then -- zero : le jeu n'a peut-etre pas repondu pour cette famille
            break
        elseif p and p.genre == genre and p.sujet == sujet and trouvees[code] and not self:active_de(code) then
            trouvees[code] = nil
            mains = string.sub(mains, 1, i - 1) .. string.sub(mains, i + Memoire.CODE)
            notees -= 1
            retirees += 1
            local b = self.etat.bilans[genre]
            if b then
                b.n = math.max(0, b.n - 1)
            end
        end
    end
    self.etat.mains = mains
    if retirees + ajoutees > 0 then
        self.stocks[genre], self.sale = nil, true
        self.journal(`controle : {genre}, {retirees} retirees, {ajoutees} ajoutees`)
        self:afficher()
    end
end

function Coeur:controler_au_chargement()
    local chargement = if self.suivi then self.suivi.chargement or 0 else 0
    if chargement ~= self.controlee then
        self.controlee, self.a_controler, self.controle_a = chargement, {}, self.horloge + CONTROLE
        for genre in self.genres do
            table.insert(self.a_controler, genre)
        end
    elseif self.horloge >= self.controle_a and #self.a_controler > 0 then
        self:controler(table.remove(self.a_controler) :: string)
        if #self.a_controler == 0 then
            self.journal("controle : fini")
        end
    end
end

-- Une phrase de Jason, de Lucia ou d'un contact. `quoi` separe les repetitions : une demande recente
-- n'empeche pas une conclusion.
function Coeur:phrase(quoi: string, voix, propres: { string }?, sans_jour: boolean?): string
    local recentes = self.etat.recentes[quoi] or {}
    self.etat.recentes[quoi] = recentes
    local jour = self:suites().jour
    return Texte.tirer(voix, propres, recentes, self.hasard, if jour and (sans_jour or self:nuit()) then function(t)
        return Texte.contient(t, jour)
    end else nil)
end

-- ---------------------------------------------------------------- echanges
--
-- Un message lit le precedent : le contact releve le ton ou la question du personnage, ne redemande pas ce qui vient
-- d'etre dit, et le personnage repond quand le contact lui demande quelque chose. Les textes sont dans suites_*.luau.

-- Lucia envoie volontiers deux textos d'affilee, Jason rarement.
local COUPE = { lucia = 2, jason = 5, contact = 3 }
function Coeur:couper(texte: string, qui: string): string
    return if self.hasard(COUPE[qui]) == 1 then Texte.aerer(texte) else texte
end

-- Rang de la reaction du contact, et mot qui repond d'abord a ce que le personnage vient d'ecrire.
function Coeur:reagir(a, dit: string): (number, string?)
    local suites = self:suites()
    local s = suites[a.g] or {}
    local _, contact = self:contact(a.g)
    local _, rang = Texte.reaction(contact, self.par_code[a.p].id, function(i)
        local suite = s.apres and s.apres[i]
        return suite ~= nil and suite.evite ~= nil and Texte.contient(dit, suite.evite)
    end)
    if suites.suite and Texte.contient(dit, suites.suite) then
        return rang, if self:stock(a.g) > 0 then self:phrase("contact:encore", { entieres = if self:vouvoie(a.g) and suites.encore_vous then suites.encore_vous else suites.encore }) else nil
    end
    local ton = suites.tons and Texte.ton(dit, suites.tons)
    if ton and s[ton] then
        return rang, self:phrase("contact:" .. a.g .. ton, { entieres = s[ton] })
    end
    return rang, nil
end

-- Ce que le personnage repond a cette reaction, si elle appelle une reponse.
function Coeur:replique(genre: string, rang: number, auteur: string): string?
    local s = self:suites()[genre]
    local suite = s and s.apres and s.apres[rang]
    if not suite or (suite.parfois and self.hasard(2) == 1) then
        return nil
    end
    return self:phrase(auteur .. ":suite:" .. genre .. rang, { entieres = suite[auteur] })
end

-- `montrer` : le joueur n'est pas dans la conversation, la reponse part toute seule sous ses yeux.
function Coeur:repondre(a, montrer: boolean)
    local auteur = self:auteur()
    local texte = if montrer then self:conclusion(a, auteur) else self:proposition(a.g, if a.w then "oui" else "trouve", a)
    if montrer then
        if self.etat.reglages.geste then
            self.monde.geste(auteur)
        end
        if self.canal then
            self:appeler("envoi", auteur, if self.canal.limites.emojis then texte else Texte.sans_emojis(texte))
        end
    end
    self.ecrit[a.g], a.c = true, true
    self:message(a.g, { d = auteur, t = self:couper(texte, auteur) })
    self:programmer(self:entre(REACTION), function()
        self:clore(a, texte)
    end)
end

-- Ce que le personnage a ecrit en dernier dans cette conversation.
function Coeur:dernier_mot(genre: string): string
    local messages = self.etat.conversations[genre] or {}
    for i = #messages, 1, -1 do
        if PERSONNAGES[messages[i].d] then
            return messages[i].t or ""
        end
    end
    return ""
end

-- Un emoji a la place de la reaction, pour les contacts qui en envoient. Jamais quand il a quelque chose a dire : une suite a
-- l'histoire, ou une reponse a ce que le personnage vient d'ecrire.
function Coeur:emoji(a, mot: string?): string?
    local regle = Emojis[a.g]
    if not regle or mot or self.textes(self:langue(), a.g)["fin:" .. a.p] or self.hasard(regle[1]) > 1 then
        return nil
    end
    return regle[2][self.hasard(#regle[2])]
end

-- Le contact reagit a la conclusion `texte`, puis la conversation se termine.
function Coeur:clore(a, texte: string)
    self:oublier(a)
    local rang, mot = self:reagir(a, texte)
    local emoji = self:emoji(a, mot)
    self:message(a.g, { d = "contact", r = a.p, i = if emoji then nil else rang, a = emoji or mot }) -- un emoji se passe de rang
    local qui = self:auteur()
    local replique = if emoji then nil else self:replique(a.g, rang, qui)
    local delai = if replique then self:entre(REPLIQUE) else 0
    if replique then
        self:programmer(delai, function()
            self:ecrire_seul(a.g, qui, replique)
        end)
    end
    local bilan = self:bilan({ genre = a.g, sujet = self.par_code[a.p].sujet })
    if bilan then
        local dernier = self:stock(a.g) == 0 and #self:ouvertes(a.g) == 0
        self:programmer(delai + self:entre(BILAN), function()
            self:message(a.g, { d = "contact", t = bilan })
            if dernier then
                self:acquiescer(a.g, "adieu")
            end
        end)
    elseif (self:suites().au_revoir or {})[a.g] and self.hasard(AU_REVOIR) == 1 then
        self:programmer(delai + self:entre(BILAN), function()
            self:saluer(a.g)
        end)
    end
end

-- Fin d'echange, quand plus rien n'est ouvert avec ce contact. "Sur demande", personne n'ecrit de soi-meme : le contact
-- ne promet alors pas de le faire.
function Coeur:saluer(genre: string)
    local textes = (self:suites().au_revoir or {})[genre]
    if not textes or self.commandes[genre] or self.etat.reglages.coupes[genre] or self:active(genre) or self:stock(genre) == 0 then
        return
    end
    local liste = table.clone(textes.dispo)
    if self.etat.reglages.frequence ~= "pause" then
        table.move(textes.ecrira, 1, #textes.ecrira, #liste + 1, liste)
    end
    self:message(genre, { d = "contact", t = liste[self.hasard(#liste)] })
    if self.hasard(2) == 1 then
        self:acquiescer(genre, "a_plus")
    end
end

-- ---------------------------------------------------------------- mots du contact

-- Une phrase de situation, seule ou suivie d'un mot propre au contact. Les personnalites sont dans voix_*.luau.
local SECHE = { precision = true, bloque = true, autre = true, erreur = true } -- la reponse suffit : un mot du contact une fois sur trois
local ENCOURAGE = { moitie = true, trois_quarts = true, reste = true, une = true, compte = true }
function Coeur:dire(genre: string, quoi: string, n: number?, sans_jour: boolean?): string
    local langue = self:langue()
    local base, perso = self:phrases_communes(genre)[quoi], self.phrases(langue).voix[genre]
    local texte
    if perso and quoi == "epuise" then -- plus rien a chercher : ni conseil ni impatience
        texte = self:couper(self:phrase("contact:epuise", base, perso.epuise), "contact")
    elseif perso and not (SECHE[quoi] and self.hasard(3) > 1) then
        local mots, melees = if ENCOURAGE[quoi] then perso.encore elseif quoi == "fini" then perso.epuise else perso.tics, {}
        for _, debut in base.entieres do
            for _, fin in mots do
                table.insert(melees, debut .. (if #melees % 2 == 0 then " " else "\n") .. fin)
            end
        end
        texte = self:phrase("contact:" .. quoi, { entieres = melees, debuts = base.debuts, fins = base.fins }, perso[quoi] or base.entieres, sans_jour)
    else
        texte = self:couper(self:phrase("contact:" .. quoi, base), "contact")
    end
    return (string.gsub(texte, "{n}", tostring(n or 0)))
end

-- Ou en est le joueur : 0 au debut, puis la moitie, les trois quarts, 10, 5, 3, 1, et 7 quand tout est trouve.
local PALIERS = { "moitie", "trois_quarts", "reste", "reste", "reste", "une", "fini" }
local function palier(reste: number, total: number): number
    return if reste <= 0 then 7 elseif reste == 1 then 6 elseif reste <= 3 then 5 elseif reste <= 5 then 4 elseif reste <= 10 then 3
        elseif reste <= total / 4 then 2 elseif reste <= total / 2 then 1 else 0
end

-- Un mot d'encouragement apres une trouvaille, seulement quand un cap est passe. Le decompte n'est donne que si le jeu
-- compte toute la famille (genres[...].total). Pas pour les cartes : le jeu en a bien plus que nos pistes, et finir les
-- pistes n'est pas finir la collection. Pas non plus pour un contact a plusieurs sujets : "il en reste 10" ne dirait pas de quoi.
function Coeur:bilan(p): string?
    local genre = p.genre
    if self:est_astuce(genre) then
        return nil
    end
    local b = self.etat.bilans[genre] or { n = 0 }
    self.etat.bilans[genre] = b
    b.n += 1
    self.sale = true
    local reglage, reste, total = self:regle_de(p), nil, nil
    if reglage.objet_exige then
        self:verifier(genre) -- pour savoir s'il reste vraiment une piste a donner
    elseif reglage.total and self.monde.total then
        local n = self.monde.compte(reglage.compteurs)
        total = self.monde.total(reglage.compteurs)
        reste = if n and total and total > 0 and n <= total then total - n else nil
    end
    if reste == 0 then
        for _, autre in self:candidates(genre) do
            if autre.sujet == p.sujet then
                self:rayer(autre)
            end
        end
    end
    if p.sujet then
        reste = nil
    end
    if reste then
        local avant, cap = b.p or palier(reste + 1, total), palier(reste, total)
        b.p = cap
        if cap > avant then
            return self:dire(genre, PALIERS[cap], reste)
        end
    end
    if self:stock(genre) == 0 and #self:ouvertes(genre) == 0 then
        return self:dire(genre, "epuise")
    elseif not reste and table.find(BILANS, b.n) then
        return self:dire(genre, "compte", b.n)
    end
    return nil
end

function Coeur:choisir(genre: string, choix: string)
    if not self.genres[genre] or not table.find(self:choix_possibles(genre), choix) then
        return -- bouton perime : la piste a change entre-temps
    elseif self:est_hote(genre) then
        self:repondre_hote(choix)
        return
    elseif choix == "demande" or choix == "lot" then
        self:demander(genre, choix)
        return
    end
    local a = self:active(genre)
    if choix == "trouve" or choix == "oui" then
        local verdict = if choix == "oui" then "oui" else self:juger(a)
        if verdict == "oui" then
            self:marquer_trouvee(a, true)
        else
            self:contester(a, verdict)
        end
        return
    elseif choix == "erreur" then
        self:dementir(a)
        return
    elseif choix == "autre" then
        self:changer(a)
        return
    end
    local auteur, texte = self:auteur(), self:proposition(genre, choix)
    local reponse = choix
    self.recherches[a.p] = if self.recherches[a.p] then 0 else nil -- ils viennent de se parler
    if choix == "precision" then
        a.n += 1
        if self.par_code[a.p].secret then
            a.n = #ZONES_ASTUCE
        end
        if self:est_astuce(genre) and a.n == #ZONES_ASTUCE then
            reponse = "resserre"
        end
        self:poser(a)
    elseif choix == "bloque" then
        if self:est_astuce(genre) then
            a.n = #ZONES_ASTUCE -- voir palier_astuce
        end
        a.b = true
        self:poser(a)
    elseif choix == "ailleurs" then
        local vus = self.montres[a.p] or {}
        vus[a.i or 1], self.montres[a.p] = true, vus
        a.i = self:autre_lieu(a)
        self:poser(a)
    else
        a.t = true
    end
    local zone = self:nom_zone(a) -- avant la reponse : une zone peut se fermer entre-temps
    self.ecrit[genre] = true
    self:message(genre, { d = auteur, t = self:couper(texte, auteur) })
    self:programmer(self:entre(FOURNIR), function()
        local _, contact = self:contact(genre)
        self:message(genre, { d = "contact", t = if self:est_astuce(genre)
            then self:phrase(genre .. ":" .. reponse, { entieres = contact[reponse] })
            else (if zone then zone .. " : " else "") .. self:dire(genre, choix) })
    end)
end

function Coeur:evenement(quoi: string, a: any, b: any)
    if quoi == "ouverte" then
        if self.etat.non_lus[a] then
            self.etat.non_lus[a] = nil
            self.sale = true
            self:afficher()
        end
    elseif quoi == "regarder" then
        if self.genres[a] then
            self.regardee = a
            self:afficher()
        end
    elseif quoi == "anciens" then
        if self.historique and self.genres[a] and type(b) == "number" then
            self:anciens(a, b)
        end
    elseif quoi == "carnet" then
        self:appeler("carnet", Carnet.vue(self))
    elseif quoi == "reponse" then
        self:choisir(a, b)
    elseif quoi == "gps" then
        local piste = self:active_de(a)
        local voulu = if type(b) == "boolean" then b else self.gps ~= a -- la page dit ce qu'elle veut : un appui double ne l'annule pas
        if not voulu then
            if self.gps == a then
                self:arreter_gps()
            end
            if piste and self.choisies[piste.g] == a then
                self.choisies[piste.g] = nil
            end
            self.recherches[a] = nil
        elseif piste and not piste.f and self.monde.guider then
            if self.gps ~= a then
                self:guider(piste)
            end
            self.recherches[a] = self.recherches[a] or 0
            self.choisies[piste.g] = a -- les reponses parlent maintenant de cette zone
        end
        self:viser()
        self:afficher()
    elseif quoi == "reglage" and type(a) == "string" and Memoire.regler(self.etat.reglages, a, b) then
        self.sale = true
        if a == "frequence" and b ~= "pause" then
            self.etat.attente = math.min(self.etat.attente, self:entre(Memoire.FREQUENCES[b]))
        elseif a == "astuces" and b ~= "jamais" then
            self.etat.attente_astuce = math.min(self.etat.attente_astuce, Memoire.ASTUCES[b][1])
        elseif a == "suivi" and self.etat.hote == 1 then -- choix fait dans les reglages : la question n'attend plus
            self.etat.hote = 2
        elseif a == "carte" then
            self:oublier_carte()
        elseif a == "messagerie" then
            self:choisir_canal()
        elseif a == "zones" then
            for _, piste in self.etat.actives do
                if not piste.f then
                    self:poser(piste)
                end
            end
        end
        self:afficher()
    end
end

-- ---------------------------------------------------------------- messagerie

function Coeur:choisir_canal()
    local voulu = self.etat.reglages.messagerie
    local choisi, repli = nil, nil
    for _, c in self.canaux do
        local ok, utilisable = pcall(c.utilisable)
        if ok and utilisable then
            repli = repli or c
            if c.nom == voulu then
                choisi = c
            end
        end
    end
    choisi = choisi or repli
    if choisi == self.canal then
        return
    end
    self:appeler("arreter")
    self.canal = choisi
    self.journal("messagerie : " .. (if choisi then choisi.nom else "aucune"))
    self:appeler("brancher", function(...)
        if self.canal == choisi then -- un ancien canal ne commande plus rien
            self:evenement(...)
        end
    end)
    self:afficher()
end

-- ---------------------------------------------------------------- horloge

function Coeur:sauver()
    if self.suivi and self.sale then
        self.suivi.a_ecrire = true
    end
    self.sale, self.a_sauver = false, SAUVEGARDE
    local ok = self.ecrire("etat", Memoire.ecrire(self.etat))
    for genre in self.conversations_sales do
        ok = self.ecrire(Memoire.cle(genre), self.etat.conversations[genre]) and ok
    end
    table.clear(self.conversations_sales)
    if self.historique then
        self.historique:sauver()
    end
    if not ok then -- plus de place : les vieux messages s'en vont du fichier, jamais la progression
        for genre, messages in self.etat.conversations do
            local n = #messages
            self.ecrire(Memoire.cle(genre), table.move(messages, math.max(1, n - Memoire.COURT + 1), n, 1, {}))
        end
        ok = self.ecrire("etat", Memoire.ecrire(self.etat))
    end
    if not ok and not self.signale.memoire then
        self.signale.memoire = true
        self.journal("la memoire du mod n'a pas pu etre ecrite")
    end
end

function Coeur:tick(dt: number)
    self.horloge += dt
    self.a_verifier -= dt
    if self.a_verifier <= 0 then
        self.a_verifier = CANAL
        self:choisir_canal()
    end

    local dues = {}
    for i = #self.file, 1, -1 do
        if self.file[i].t <= self.horloge then
            table.insert(dues, 1, table.remove(self.file, i))
        end
    end
    for _, d in dues do
        d.action()
    end

    if self.historique and self.historique.muet then
        self:perdre_historique()
    end
    if self.historique and Historique.preparer(self:langue()) and #self.a_relire > 0 then
        local genre = table.remove(self.a_relire, 1) :: string
        if not self:relire(genre) then
            table.insert(self.a_relire, 1, genre)
        elseif self.chargements > 0 or #self.a_relire == 0 then
            self:afficher()
        end
    end
    self:accueillir()
    local r = self.etat.reglages
    self.etat.attente_astuce = math.max(0, self.etat.attente_astuce - dt)
    self.etat.repos = math.max(0, self.etat.repos - dt)
    self.a_detecter -= dt
    local detecter = self.a_detecter <= 0
    if detecter then
        self.a_detecter = DETECTION
        detecter = #self.a_relire == 0 -- une autre partie viderait des conversations que l'historique n'a pas encore
            and not (self.suivi and self.suivi:tick()) -- d'abord savoir de quelle partie on parle
    end
    if detecter then
        for _, a in table.clone(self.etat.actives) do
            if not a.f and self.monde.trouvee(self.par_code[a.p]) == true
                and (not self:est_astuce(a.g) or self.monde.disponible()) then -- une mission se finit d'abord
                self.prises[cle_de(a.g, self.par_code[a.p].sujet)] = self.horloge
                self:marquer_trouvee(a, false)
            end
        end
        self:compter()
        self:reperer_surprises()
        self:reperer_vehicule()
        self:reperer_fouilles()
        self:reperer_passage()
        self:prendre_des_nouvelles()
        self:reperer_lieux()
        self:reperer_mission()
        self:controler_au_chargement()
        self.reste_inconnus = r.frequence == "pause" and #self:inconnus() > 0
        if r.astuces ~= "jamais" and self.canal and self.etat.attente_astuce == 0 and self.etat.repos == 0
            and self.monde.disponible() then
            self:raconter()
        end
        local avant, change = self.dernier_auteur, self:viser()
        if self.gps and self.monde.guide and not self.monde.guide() then
            self.gps, change = nil, true -- arrive, ou le joueur a choisi une autre destination
        end
        if self:auteur() ~= avant or change then
            self:afficher() -- l'autre personnage a ses propres reponses
        end
    end

    if #self.a_relire > 0 then
        -- une autre partie arrive : les contacts attendent de savoir ce qu'ils se sont deja dit
    elseif r.frequence ~= "pause" and self.canal then -- un contact n'a jamais deux pistes spontanees : leur nombre reste borne
        self.etat.attente = math.max(0, self.etat.attente - (if self:en_cours() < r.max_actives then dt else dt * PLEIN))
        if self.etat.attente == 0 and self.monde.disponible() then
            self:proposer()
        end
    elseif self.reste_inconnus and self.canal then
        self.etat.attente = math.max(0, self.etat.attente - dt)
        if self.etat.attente == 0 and self.monde.disponible() then
            self:rencontrer()
        end
    end

    self.a_sauver -= dt
    if self.sale or self.a_sauver <= 0 then
        self:sauver()
    end
end

function Coeur:arreter()
    self:sauver()
    for _, a in self.etat.actives do
        self.monde.retirer(a.p)
    end
    self:appeler("arreter")
    self.canal = nil
end

return { nouveau = nouveau, code_de = code_de }
