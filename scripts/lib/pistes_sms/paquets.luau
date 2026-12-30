--!nonstrict
-- Le contenu du mod, par paquets : un dossier par paquet, un dossier par contact. Le reste du mod n'en connait aucun.
-- Pas de dossier de plus : VISE refuse require() au-dela de quatre niveaux.
-- Retirer un paquet : l'enlever de liste_paquets.luau, puis supprimer son dossier c'est tout.
--
-- <paquet>/paquet.luau : contacts, la liste des dossiers ; genres, facultatif, des regles sans dossier ; langues, celles
--   que le paquet parle (les autres recoivent l'anglais) ; credits, a la fin des reglages : titre, et des paragraphes par
--   langue ; donnees(), voir charger.
-- <paquet>/<contact>/fiche.luau : regles.
-- <paquet>/<contact>/<langue>.luau : voix (voir texte ci-dessous), jason et lucia (ce qu'ils disent de la trouvaille),
--   au_revoir, presente, echanges (voir suites_fr.luau).
--   tons, facultatif : les mots de jason et lucia ci-dessus qui disent leur ton (rire, emu, choc, fier), pour que le contact y reponde.
--   Avec plusieurs sujets, jason et lucia ont une liste par sujet : { murs = { ... } }.
--   voix : tics, a la suite d'une reponse ; encore, encouragements, apres un decompte ; lot, il donne plusieurs pistes ;
--   epuise, il n'a plus rien. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
--
-- Une piste peut en remplacer de plus vieilles, disparues du mod : a, leurs codes. L'une d'elles trouvee compte pour elle.
--
-- Regles d'un contact. S'il a plusieurs sujets, seules couleur, vous et apres restent ici ; le reste va dans
-- sujets = { [nom] = regles }, ou apres peut aussi retenir un seul sujet. Chaque piste dit alors le sien (sujet).
-- compteurs : familles d'objets du jeu, relevees par Leonida-Map-Tracker et CompletionistVI (licence MIT).
-- Quand le jeu en compte une de plus pres d'un lieu, la piste est trouvee. total : le compte du jeu sert aussi aux
-- encouragements ("il en reste 10"). statistique : un compteur general. armes, modeles, fouille : voir coeur.luau.
-- Sans rien de tout cela, le joueur dit lui-meme "trouve" ; ce choix reste en secours partout.
-- surprises : familles ou le contact reagit quand le joueur prend une chose qu'il n'avait pas indiquee, voir
-- echanges.surprise : seule, et zone quand une de ses zones reste ouverte.
-- sur_place : rien ne se ramasse, on regarde, on ouvre ou on casse.
-- vous : il vouvoie Jason et Lucia ; les phrases communes a tous les contacts suivent.
-- icone : au centre des zones, voir jeu.luau ; celle des rumeurs est choisie par coeur.luau.
-- apres : le contact n'ecrit pas de lui-meme avant ces missions, voir astuces.luau. hors_temoin : voir parties.luau.
-- couleur : celle des zones, voir jeu.luau. Violet, ce qui se ramasse ; prune, ce qui se regarde ou se casse ; cuivre, les
-- armes et le butin ; blanc, les rumeurs.
local M = {}

local noms, paquets = require("pistes_sms/liste_paquets"), {}
for _, nom in noms do
    paquets[nom] = require("pistes_sms/" .. nom .. "/paquet")
end

-- faire(contact, ses textes), pour chaque dossier de contact.
local function pour_chacun(langue: string, faire: (string, any) -> ())
    for nom, paquet in paquets do
        local parlee = if paquet.langues[langue] then langue else "en"
        for _, contact in paquet.contacts do
            faire(contact, require("pistes_sms/" .. nom .. "/" .. contact .. "/" .. parlee))
        end
    end
end

function M.voix(langue: string)
    local t = {}
    pour_chacun(langue, function(contact, textes)
        t[contact] = textes.voix
    end)
    return t
end

function M.suites(t, langue: string)
    pour_chacun(langue, function(contact, textes)
        t.au_revoir[contact], t.presente[contact], t[contact] = textes.au_revoir, textes.presente, textes.echanges
        for ton, mots in textes.tons or {} do
            for _, mot in mots do
                table.insert(t.tons[ton], mot)
            end
        end
    end)
    return t
end

-- Le meme bloc de phrases, avec celles de `autres` a la place des leurs.
local function remplacer(v, autres)
    if type(v) == "string" then
        return autres[v] or v
    end
    local t = {}
    for k, x in v do
        t[k] = remplacer(x, autres)
    end
    return t
end

function M.phrases(t, langue: string)
    t.contact_vous = if t.vous then remplacer(t.contact, t.vous) else t.contact
    pour_chacun(langue, function(contact, textes)
        for _, qui in { "jason", "lucia" } do
            if textes[qui][1] then
                t[qui].contacts[contact] = textes[qui]
            else -- une liste par sujet
                for sujet, liste in textes[qui] do
                    t[qui].contacts[contact .. ":" .. sujet] = liste
                end
            end
        end
    end)
    return t
end

function M.credits(langue: string)
    local t = {}
    for _, nom in noms do
        local c = paquets[nom].credits
        table.insert(t, { titre = c.titre, textes = c[langue] })
    end
    return t
end

-- Tout ce que les paquets apportent. pistes, contacts : par contact. textes (langue, contact) -> { [code] = texte }.
function M.charger()
    local d = { genres = {}, pistes = {}, contacts = {} }
    local de = {} -- contact -> donnees de son paquet
    for _, nom in noms do
        local paquet = paquets[nom]
        for contact, regles in paquet.genres or {} do
            d.genres[contact] = regles
        end
        for _, contact in paquet.contacts do
            d.genres[contact] = require("pistes_sms/" .. nom .. "/" .. contact .. "/fiche").regles
        end
        local p = paquet.donnees()
        for _, quoi in { "pistes", "contacts" } do
            for contact, v in p[quoi] do
                d[quoi][contact], de[contact] = v, p
            end
        end
    end
    d.textes = function(langue: string, contact: string)
        return de[contact].textes(langue, contact)
    end
    return d
end

return M
