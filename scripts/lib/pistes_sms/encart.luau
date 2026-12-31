--!nonstrict
-- L'encart d'un SMS, en bas a droite de l'ecran, la ou le jeu montre les siens.
-- Dessine avec les outils de VISE (police du jeu). Rien n'est dessine tant qu'aucun encart n'est a l'ecran.
local Draw = require("ui_kit_draw")
local Texte = require("pistes_sms/texte")

local M = {}

local LARGEUR, MARGE, ESPACE, BORD = 430, 40, 10, 16
local PORTRAIT = 56
local RAYON = 26 -- angles arrondis, demande apres le premier essai en jeu
local NOM, CORPS = 21, 20 -- taille des lettres
local DUREE, ENTREE, SORTIE = 7.5, 0.25, 0.4 -- secondes ; 7,5 s est la duree relevee dans le jeu
local MAXIMUM = 2
local RANGEMENT = 0.6 -- secondes : le telephone finit de descendre
local EN_VOITURE = 260 -- le compteur de vitesse occupe le bas de l'ecran
local FONDS = { contact = { 20, 18, 30, 0.88 }, moi = { 92, 34, 84, 0.9 } }

-- L'image d'un contact, celle que le joueur a choisie dans les reglages (Memoire.PORTRAITS).
function M.image(id: string, portraits: string): string
    return "lib/pistes_sms/" .. (if portraits == "avatars" then "avatars" else "portraits") .. "/" .. id .. ".png"
end

-- Un SMS recu telephone ouvert n'a pas d'encart : le telephone est a la meme place. Il attend ici, et se montre une fois
-- le telephone range si personne ne l'a lu. Un seul par conversation, le dernier.
-- montrer(e) ; non_lu(id) -> boolean
function M.attente(montrer, non_lu)
    local attente, liste = {}, {}

    function attente.recevoir(id: string, e, ouvert: boolean)
        if not ouvert then
            montrer(e)
            return
        end
        for i, x in liste do
            if x.id == id then
                table.remove(liste, i)
                break
            end
        end
        table.insert(liste, { id = id, e = e })
    end

    function attente.tick(ouvert: boolean)
        if ouvert or #liste == 0 then
            return
        end
        local dus = liste
        liste = {}
        for _, x in dus do
            if non_lu(x.id) then
                x.e.delai = RANGEMENT
                montrer(x.e)
            end
        end
    end

    return attente
end

function M.nouveau()
    local encart = { liste = {} }

    -- e : nom, texte (sans emojis), portrait (nil pour le personnage joue), moi, delai
    function encart.ajouter(e)
        table.insert(encart.liste, { nom = Texte.pour_ecran(e.nom), texte = Texte.pour_ecran(e.texte), portrait = e.portrait, moi = e.moi, age = -(e.delai or 0) })
        while #encart.liste > MAXIMUM do
            table.remove(encart.liste, 1)
        end
    end

    function encart.vider()
        table.clear(encart.liste)
    end

    local function mesurer(e)
        e.image = if e.portrait then Draw.picture(e.portrait) else nil
        e.gauche = BORD + (if e.image then PORTRAIT + 14 else 0)
        local large = LARGEUR - e.gauche - BORD
        local _, h = Draw.text(e.texte, 0, 0, { size = CORPS, wrap = large, measure = true })
        e.large = large
        e.ligne = Draw.line_height(NOM, "bold") + 2
        e.haut = math.max(e.ligne + h, if e.image then PORTRAIT else 0) + BORD * 2
    end

    function encart.tick(dt: number, en_voiture: boolean)
        if #encart.liste == 0 then
            return
        end
        for i = #encart.liste, 1, -1 do
            encart.liste[i].age += dt
            if encart.liste[i].age >= DUREE then
                table.remove(encart.liste, i)
            end
        end
        Draw.begin_frame(dt)
        local bas = Draw.height() - (if en_voiture then EN_VOITURE else MARGE)
        for i = #encart.liste, 1, -1 do -- le plus recent en bas
            local e = encart.liste[i]
            if e.age >= 0 then
                if not e.haut then
                    mesurer(e)
                end
                local entree = math.min(1, e.age / ENTREE)
                Draw.set_alpha(math.min(entree, (DUREE - e.age) / SORTIE))
                local x, y = Draw.width() - MARGE - LARGEUR + (1 - entree) * 40, bas - e.haut
                Draw.round_rect(x, y, LARGEUR, e.haut, RAYON, if e.moi then FONDS.moi else FONDS.contact)
                if e.image then
                    Draw.image(e.image, x + BORD, y + BORD, PORTRAIT, PORTRAIT)
                end
                Draw.text(e.nom, x + e.gauche, y + BORD, { size = NOM, face = "bold", max_width = e.large })
                Draw.text(e.texte, x + e.gauche, y + BORD + e.ligne, { size = CORPS, wrap = e.large, color = { 232, 230, 240, 1 } })
                bas = y - ESPACE
            end
        end
        Draw.set_alpha(1)
        Draw.end_frame()
    end

    return encart
end

return M
