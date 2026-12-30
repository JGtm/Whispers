--!nonstrict
-- Le brouillard de la carte : ne pas envoyer le joueur a l'autre bout d'un Etat qu'il n'a pas encore vu.
-- Reglage "carte" : "alentours" (la zone peut effleurer l'inconnu), "decouvertes" (son centre est decouvert), "partout".
-- C'est une preference, pas un mur : sans piste en terrain connu, le contact donne la plus proche du joueur (coeur.luau).
local M = {}

local MARGE = 250 -- metres : la plus grande zone en fait 200, elle touche donc presque le terrain connu
local QUESTIONS = 400 -- posees au jeu pour un tirage, au plus : VISE limite le travail d'un script
local CENTRE, AUTOUR = { { 0, 0 } }, { { 0, 0 } }
for i = 0, 7 do
    table.insert(AUTOUR, { MARGE * math.cos(i * math.pi / 4), MARGE * math.sin(i * math.pi / 4) })
end

-- Rend connue(x, y) -> boolean et epuise() -> boolean, ou nil s'il n'y a rien a filtrer.
-- Le jeu doit d'abord reconnaitre l'endroit ou se tient le joueur : sans cette preuve, on ne le croit pas quand il repond
-- "non" partout, et les pistes partent comme avant.
function M.lecteur(coeur)
    local reglage, lire = coeur.etat.reglages.carte, coeur.monde.decouvert
    if reglage == "partout" or not lire then
        return nil
    end
    if not coeur.carte_lue then
        local x, y = nil, nil
        if coeur.monde.position then
            x, y = coeur.monde.position()
        end
        if not x or lire(x, y) ~= true then
            return nil
        end
        coeur.carte_lue = true
    end
    local points, posees = if reglage == "decouvertes" then CENTRE else AUTOUR, 0
    return function(x: number, y: number): boolean
        for _, d in points do
            posees += 1
            if lire(x + d[1], y + d[2]) ~= false then -- nil : le jeu ne repond plus, on ne retient rien
                return true
            end
        end
        return false
    end, function(): boolean
        return posees >= QUESTIONS
    end
end

return M
