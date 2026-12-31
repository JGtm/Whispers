--!nonstrict
-- Ce que le mod retient d'une session a l'autre. VISE accorde 64 Kio par script et 1024 valeurs par
-- cle : les pistes trouvees tiennent en 6 caracteres chacune, chaque conversation a sa propre cle et
-- garde ses 20 derniers messages. Les plus anciens sont dans historique.luau.
local Rangs = require("pistes_sms/rangs")

local M = {}

M.VERSION = 1
M.MESSAGES = 20
M.COURT = 8 -- par conversation, dans le fichier seulement, si les 64 Kio de VISE ne suffisent plus
M.CODE = 6
M.ENDROITS = 40 -- rumeurs fermees dont on retient l'endroit, toutes parties confondues

-- Delai entre deux pistes, en secondes de jeu.
M.FREQUENCES = { souvent = { 8 * 60, 15 * 60 }, normal = { 20 * 60, 40 * 60 }, rare = { 40 * 60, 70 * 60 } }
-- Delai entre deux rumeurs de Rita ou de Wendell.
M.ASTUCES = { rare = { 3 * 3600, 4 * 3600 }, normal = { 1.5 * 3600, 2.5 * 3600 } }
M.THEMES = { "whispers", "ocean", "crepuscule", "everglades", "neon", "noir", "clair" } -- couleurs : themes.css de l'appli
M.BULLES = { "classiques", "assorties", "sobres", "contrastees" } -- celles de Jason et de Lucia
M.PORTRAITS = { "illustres", "avatars" } -- visages des contacts : un dossier d'images chacun, voir construire.py
local CHOIX = {
    astuces = { "jamais", "rare", "normal" },
    bulles = M.BULLES,
    carte = { "alentours", "decouvertes", "partout" },
    frequence = { "souvent", "normal", "rare", "pause" },
    langue = { "auto", "fr", "en", "es" },
    messagerie = { "auto", "pistes", "messages" },
    portraits = M.PORTRAITS,
    theme = M.THEMES,
    zones = { "grande", "moyenne", "petite" },
}

function M.reglages()
    return { frequence = "normal", astuces = "rare", max_actives = 2, zones = "grande", carte = "alentours", theme = "whispers", bulles = "classiques", portraits = "illustres", langue = "auto", messagerie = "auto", geste = true, tous = false, suivi = true, coupes = {} }
end

-- Applique un reglage s'il est valable. `coupes` se regle contact par contact : "coupe:cards".
function M.regler(reglages, nom: string, valeur: any): boolean
    local coupe = string.match(nom, "^coupe:(%w+)$")
    if coupe then
        if type(valeur) ~= "boolean" then
            return false
        end
        reglages.coupes[coupe] = if valeur then true else nil
        return true
    elseif CHOIX[nom] then
        if not table.find(CHOIX[nom], valeur) then
            return false
        end
    elseif nom == "max_actives" then
        if type(valeur) ~= "number" or valeur ~= math.floor(valeur) or valeur < 1 or valeur > 5 then
            return false
        end
    elseif nom == "geste" or nom == "tous" or nom == "suivi" then
        if type(valeur) ~= "boolean" then
            return false
        end
    else
        return false
    end
    reglages[nom] = valeur
    return true
end

local function neuf()
    return {
        v = M.VERSION, trouvees = {}, attente = nil, actives = {}, dernier = nil,
        tour = {}, recentes = {}, conversations = {}, non_lus = {}, bilans = {}, mains = "", endroits = "", reglages = M.reglages(),
    }
end

local function table_ou(v, defaut)
    return if type(v) == "table" then v else defaut
end

function M.cle(genre: string): string
    return "conversation:" .. genre
end

-- v, y, s : passages du joueur ; e : le contact a deja dit non ; w : il attend une reponse ; j : il a pris des nouvelles ; u : compte du jeu a l'envoi.
local function piste_ouverte(a: any): any
    if type(a) ~= "table" or type(a.p) ~= "string" or type(a.g) ~= "string" then
        return nil
    end
    local n = if type(a.n) == "number" then math.clamp(math.floor(a.n), 0, 2) else 0
    return { p = a.p, g = a.g, n = n, b = a.b == true, t = a.t == true, f = a.f == true,
        i = if type(a.i) == "number" then a.i else nil, m = a.m == true, v = a.v == true, d = a.d == true, c = a.c == true,
        k = if type(a.k) == "number" then a.k else nil, q = if type(a.q) == "string" then a.q else nil,
        y = a.y == true, s = a.s == true, e = a.e == true, w = a.w == true, j = a.j == true, u = if type(a.u) == "number" then a.u else nil }
end

local function conversation(brut: any)
    local propres = {}
    for _, m in table_ou(brut, {}) do
        if type(m) == "table" and type(m.d) == "string" and type(m.h) == "number"
            and (type(m.p) == "string" or type(m.r) == "string" or type(m.t) == "string") then
            m.c = if type(m.c) == "string" then m.c else nil
            m.a = if type(m.a) == "string" then m.a else nil -- un mot avant la reaction
            m.s = if type(m.s) == "string" then m.s else nil -- place dans un envoi de plusieurs pistes
            m.i = if type(m.i) == "number" then m.i else nil -- rang de la reaction
            m.n = if type(m.n) == "number" then m.n else nil -- adresse dans historique.luau
            table.insert(propres, m)
        end
    end
    return propres
end

-- Relit la memoire. Une valeur abimee ou inconnue est ignoree, jamais fatale.
function M.lire(lire: (string) -> any, contacts)
    local e = neuf()
    local brut = lire("etat")
    if type(brut) ~= "table" or brut.v ~= M.VERSION then
        return e
    end
    if type(brut.trouvees) == "string" then
        for i = 1, #brut.trouvees - M.CODE + 1, M.CODE do
            e.trouvees[string.sub(brut.trouvees, i, i + M.CODE - 1)] = true
        end
    end
    if type(brut.rangs) == "string" and #brut.rangs % 2 == 0 and not string.find(brut.rangs, "%X") then
        Rangs.relire((string.gsub(brut.rangs, "%x%x", function(o)
            return string.char(tonumber(o, 16) :: number)
        end)), e.trouvees)
    end
    if type(brut.attente) == "number" and brut.attente >= 0 and brut.attente < 86400 then
        e.attente = brut.attente
    end
    e.attente_astuce = if type(brut.attente_astuce) == "number" then math.clamp(brut.attente_astuce, 0, 4 * 3600) else nil
    e.temoin = if type(brut.temoin) == "number" then brut.temoin else nil -- voir parties.luau
    e.partie = if type(brut.partie) == "number" then brut.partie else nil
    e.hote = if brut.hote == 1 or brut.hote == 2 then brut.hote else nil -- voir Coeur:accueillir
    e.repos = if type(brut.repos) == "number" then math.clamp(brut.repos, 0, 3600) else nil
    e.dernier = if type(brut.dernier) == "string" then brut.dernier else nil
    for _, a in table_ou(brut.actives, {}) do
        local propre = piste_ouverte(a)
        if propre then
            table.insert(e.actives, propre)
        end
    end
    -- Pistes dites trouvees a la main, dans l'ordre, chez les contacts dont le jeu tient le compte. Voir Coeur:controler.
    e.mains = if type(brut.mains) == "string" and #brut.mains % M.CODE == 0 then brut.mains else ""
    e.endroits = if type(brut.endroits) == "string" then brut.endroits else ""
    for quoi, liste in table_ou(brut.recentes, {}) do
        if type(quoi) == "string" then
            e.recentes[quoi] = {}
            for _, t in table_ou(liste, {}) do
                if type(t) == "number" then
                    table.insert(e.recentes[quoi], t)
                end
            end
        end
    end
    for _, genre in table_ou(brut.tour, {}) do -- les contacts a rumeurs, du plus ancien au dernier qui a parle
        if type(genre) == "string" and contacts[genre] and not table.find(e.tour, genre) then
            table.insert(e.tour, genre)
        end
    end
    for genre, b in table_ou(brut.bilans, {}) do -- n : trouvailles avec ce contact ; p : dernier cap annonce
        if type(genre) == "string" and type(b) == "table" and type(b.n) == "number" then
            e.bilans[genre] = { n = b.n, p = if type(b.p) == "number" then b.p else nil }
        end
    end
    for genre in contacts do
        e.conversations[genre] = conversation(lire(M.cle(genre)))
    end
    for genre, n in table_ou(brut.non_lus, {}) do
        if type(genre) == "string" and type(n) == "number" then
            e.non_lus[genre] = n
        end
    end
    local r = table_ou(brut.reglages, {})
    for nom in M.reglages() do
        if nom == "coupes" then
            for genre, v in table_ou(r.coupes, {}) do
                M.regler(e.reglages, "coupe:" .. tostring(genre), v)
            end
        else
            M.regler(e.reglages, nom, r[nom])
        end
    end
    return e
end

-- Ou s'est fermee une rumeur a plusieurs endroits. Un seul texte, "partie:code:rang;" du plus ancien au plus recent : deux
-- parties menees en parallele ne se melangent pas.
function M.endroit(e, code: string): number?
    local debut = `{e.partie or 0}:{code}:`
    for note in string.gmatch(e.endroits, "[^;]+") do
        if string.sub(note, 1, #debut) == debut then
            return tonumber(string.sub(note, #debut + 1))
        end
    end
    return nil
end

function M.noter_endroit(e, code: string, rang: number)
    local debut, notes = `{e.partie or 0}:{code}:`, {}
    for note in string.gmatch(e.endroits, "[^;]+") do
        if string.sub(note, 1, #debut) ~= debut then
            table.insert(notes, note)
        end
    end
    table.insert(notes, debut .. rang)
    e.endroits = table.concat(notes, ";", math.max(1, #notes - M.ENDROITS + 1)) .. ";"
end

function M.ecrire(e)
    local bits, codes = Rangs.ranger(e.trouvees)
    table.sort(codes)
    local copie = table.clone(e)
    copie.trouvees = table.concat(codes)
    copie.rangs = if bits then (string.gsub(bits, ".", function(o)
        return string.format("%02x", string.byte(o))
    end)) else nil
    copie.conversations = nil -- ecrites a part, voir M.cle
    return copie
end

return M
