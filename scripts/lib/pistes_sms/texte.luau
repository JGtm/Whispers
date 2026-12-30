--!nonstrict
-- Mise en forme des messages : tirage des phrases, composition d'une piste, limites d'une messagerie.
local M = {}

M.SANS_REPETITION = 5

-- Un nombre tire du texte : une piste garde ainsi toujours les memes phrases de debut et de fin.
function M.graine(texte: string): number
    local n = 0
    for i = 1, #texte do
        n = (n * 31 + string.byte(texte, i)) % 4294967296
    end
    return n
end

local function au_sort(liste, graine: number): string
    return liste[graine % #liste + 1]
end

-- Un message peut tenir en plusieurs bulles, separees par un retour a la ligne : deux ou trois textos d'affilee.
function M.bulles(texte: string): { string }
    return string.split(texte, "\n")
end

function M.ligne(texte: string): string
    return (string.gsub(texte, "\n", " "))
end

-- Vrai si le texte finit par une question, meme suivie d'un emoji ou d'un guillemet.
function M.question(texte: string): boolean
    return string.find(texte, "%?[^%w%.!,]*$") ~= nil
end

-- Decoupage en bulles d'une piste, toujours le meme pour une piste donnee. Une question reste le dernier mot :
-- la phrase de fin s'efface, et le personnage repond. `refuse` ecarte un bonjour en pleine nuit.
-- contact.variable : ses pistes disent deja tout ; sept sur dix arrivent nues, les autres avec une phrase avant ou apres.
-- serie : place dans un envoi de plusieurs pistes ("debut", "milieu", "fin"). Un seul bonjour, une seule fin.
function M.piste(contact, id: string, corps: string, refuse: ((string) -> boolean)?, serie: string?): string
    local graine = M.graine(id)
    local debut = au_sort(contact.debuts, graine)
    if refuse and refuse(debut) then
        debut = au_sort(contact.debuts, graine + 1)
    end
    local coupe = M.graine(id .. "bulles") % 3
    local forme = if contact.variable then M.graine(id .. "forme") % 10 else 9 -- 0 a 6 : rien ; 7 et 8 : avant ; 9 : apres
    local avant, apres = not contact.variable or forme == 7 or forme == 8, forme == 9
    local texte = if serie == "milieu" or serie == "fin" or not avant then corps else debut .. (if coupe == 0 then " " else "\n") .. corps
    if M.question(corps) or serie == "debut" or serie == "milieu" or not apres then
        return texte
    end
    return texte .. (if coupe == 1 then " " else "\n") .. au_sort(contact.fins, M.graine(id .. "end")) -- ne pas changer ce mot : les anciens messages changeraient de fin
end

-- La reaction tiree pour cette piste, ou la suivante si elle parle d'un sujet deja regle. Rend aussi son rang.
function M.reaction(contact, id: string, refuse: ((number) -> boolean)?): (string, number)
    local n = #contact.reactions
    local rang = M.graine(id) % n + 1
    for _ = 2, n do
        if not refuse or not refuse(rang) then
            break
        end
        rang = rang % n + 1
    end
    return contact.reactions[rang], rang
end

-- Le ton d'une phrase, d'apres les mots de suites_*.luau : Jason et Lucia n'envoient presque pas d'emojis.
M.TONS = { "fier", "emu", "choc", "rire" }
function M.ton(texte: string, mots: { [string]: { string } }): string?
    for _, ton in M.TONS do
        if M.contient(texte, mots[ton]) then
            return ton
        end
    end
    return nil
end

function M.contient(texte: string, mots: { string }): boolean
    for _, mot in mots do
        if string.find(texte, mot, 1, true) then
            return true
        end
    end
    return false
end

-- Tire une phrase : entiere, ou un debut suivi d'une fin, ou une des `propres` a la situation.
-- `recentes` (empreintes des dernieres phrases tirees au meme titre) est tenue a jour ici.
function M.tirer(voix, propres: { string }?, recentes, hasard: (number) -> number, refuse: ((string) -> boolean)?): string
    local function tirer(): string
        local de = hasard(3)
        if de == 1 and propres then
            return propres[hasard(#propres)]
        elseif de == 2 and voix.debuts then
            return voix.debuts[hasard(#voix.debuts)] .. voix.fins[hasard(#voix.fins)]
        end
        return voix.entieres[hasard(#voix.entieres)]
    end
    local function deja(t: string): boolean
        return (refuse ~= nil and refuse(t)) or table.find(recentes, M.graine(t)) ~= nil
    end
    local texte = tirer()
    for _ = 1, 30 do
        if not deja(texte) then
            break
        end
        texte = tirer()
    end
    if deja(texte) then -- tirage malchanceux : la premiere phrase libre
        for _, t in voix.entieres do
            if not deja(t) then
                texte = t
                break
            end
        end
    end
    table.insert(recentes, M.graine(texte))
    while #recentes > M.SANS_REPETITION do
        table.remove(recentes, 1)
    end
    return texte
end

-- Decoupe un texte UTF-8 en caracteres (la bibliotheque utf8 n'existe pas dans VISE).
local function caracteres(texte: string): { string }
    local t = {}
    for c in string.gmatch(texte, "[\0-\127\194-\244][\128-\191]*") do
        table.insert(t, c)
    end
    return t
end

function M.longueur(texte: string): number
    return #caracteres(texte)
end

-- Coupe un message en deux bulles, entre deux phrases, au plus pres du milieu. Une phrase trop courte reste collee.
local COURTE = 8
function M.aerer(texte: string): string
    if string.find(texte, "\n", 1, true) then
        return texte
    end
    local choix, ecart = nil, math.huge
    for i in string.gmatch(texte, "()[%.!%?\128-\191] [%u\194\195]") do -- i : dernier octet avant l'espace
        local fin = string.byte(texte, i)
        local emoji = fin >= 128 and i > 3
            and (string.byte(texte, i - 3) >= 240 or string.sub(texte, i - 2, i) == "\u{FE0F}" or string.sub(texte, i - 2, i) == "…")
        local d = math.abs(i - #texte / 2)
        if (fin < 128 or emoji) and i >= COURTE and #texte - i > COURTE and d < ecart then
            choix, ecart = i, d
        end
    end
    return if choix then string.sub(texte, 1, choix) .. "\n" .. string.sub(texte, choix + 2) else texte
end

local function retirer_emojis(texte: string): string
    local t = {}
    for _, c in caracteres(texte) do
        local a, b = string.byte(c, 1, 2)
        local emoji = a >= 240 or (a == 226 and b >= 152 and b <= 158) or c == "\u{FE0F}" or c == "\u{200D}"
            or c == "\u{2640}" or c == "\u{2642}"
        if not emoji then
            table.insert(t, c)
        end
    end
    local net = string.gsub(table.concat(t), " +", " ")
    net = string.gsub(net, " *\n *", "\n")
    net = string.match(net, "^\n*(.-)\n*$") or net
    return string.match(net, "^ *(.-) *$") or ""
end

function M.emoji_seul(texte: string): boolean
    return texte ~= "" and retirer_emojis(texte) == ""
end

function M.sans_emojis(texte: string): string
    local net = retirer_emojis(texte)
    if net == "" then
        return if string.find(texte, "👏", 1, true) or string.find(texte, "🎉", 1, true) or string.find(texte, "🍾", 1, true) then "Bravo" else "OK"
    end
    return net
end

-- VISE ne dessine a l'ecran qu'une partie de la police du jeu ; une lettre absente y devient un "?".
-- L'appli, elle, les a toutes. Un encart ecrit donc "etre" et "coeur", comme un SMS tape vite.
local PRESENTES = {}
for _, c in caracteres("£©°·×àäçèéñöü–—‘’“”•…€←↑→↓\u{A0}") do
    PRESENTES[c] = true
end
local REMPLACEES = {}
for lettre, liste in { a = "áâãå", e = "êë", i = "íîïì", o = "óôõò", u = "úûù", y = "ýÿ", oe = "œ", ae = "æ", ss = "ß",
    A = "ÀÁÂÃÄÅ", C = "Ç", E = "ÈÉÊË", I = "ÌÍÎÏ", N = "Ñ", O = "ÒÓÔÕÖ", U = "ÙÚÛÜ", Oe = "Œ", Ae = "Æ" } do
    for _, c in caracteres(liste) do
        REMPLACEES[c] = lettre
    end
end
function M.pour_ecran(texte: string): string
    for _, espace in { "\u{A0}", " ", "" } do
        texte = string.gsub(string.gsub(texte, "«" .. espace, "“"), espace .. "»", "”")
    end
    local t = {}
    for _, c in caracteres(texte) do
        if #c == 1 or PRESENTES[c] then
            table.insert(t, c)
        else
            table.insert(t, REMPLACEES[c] or "") -- "¿" et "¡" s'en vont, comme dans un vrai SMS
        end
    end
    return table.concat(t)
end

-- Le debut d'un texte, coupe entre deux mots.
function M.extrait(texte: string, max: number): string
    local c = caracteres(texte)
    if #c <= max then
        return texte
    end
    local debut = table.concat(c, "", 1, max - 1)
    return string.gsub(string.match(debut, "^(.+) ") or debut, "[ ,;:]+$", "") .. "…"
end

-- Coupe aux espaces, sans depasser `max` caracteres. Un mot trop long est coupe net.
function M.decouper(texte: string, max: number): { string }
    local parties, ligne, taille = {}, "", 0
    for mot in string.gmatch(texte, "[^ ]+") do
        local lettres = caracteres(mot)
        if taille > 0 and taille + 1 + #lettres <= max then
            ligne ..= " " .. mot
            taille += 1 + #lettres
        else
            if taille > 0 then
                table.insert(parties, ligne)
            end
            while #lettres > max do
                table.insert(parties, table.concat(lettres, "", 1, max))
                lettres = table.move(lettres, max + 1, #lettres, 1, {})
            end
            ligne, taille = table.concat(lettres), #lettres
        end
    end
    if taille > 0 then
        table.insert(parties, ligne)
    end
    return parties
end

return M
