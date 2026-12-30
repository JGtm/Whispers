--!nonstrict
-- Le carnet : ou en est le joueur avec chaque contact, et ses zones ouvertes. Rien n'est garde ici, tout se deduit du coeur.
-- Un contact qui n'a pas encore ecrit n'est jamais nomme, et le total des rumeurs n'est pas dit : ce serait en devoiler trop.
local M = {}

local function lisible(m: number, langue: string): string
    if m < 995 then
        return `{math.max(10, math.floor(m / 10 + 0.5) * 10)} m`
    end
    local km = string.format("%.1f km", m / 1000)
    return if langue == "en" then km else (string.gsub(km, "%.", ","))
end

local function zones(coeur, textes)
    local t = {}
    for _, a in coeur.etat.actives do
        local cible, metres = coeur:cible(a)
        if cible and not a.f then
            local numero, secteur = coeur:nom_zone(a), coeur:secteur(a)
            table.insert(t, {
                code = a.p, contact = coeur:contact(a.g).id, nom = coeur:contact(a.g).nom, gps = coeur.gps == a.p,
                symbole = coeur:symbole(a),
                lieu = if numero and secteur then `{numero} · {secteur}` else numero or secteur,
                precision = textes["precision_" .. coeur:precision(a)], metres = metres,
                distance = if not metres then nil elseif metres <= cible.r then textes.sur_place else lisible(metres, coeur:langue()),
            })
        end
    end
    table.sort(t, function(a, b)
        local da, db = a.metres or 0, b.metres or 0
        return if da == db then a.code < b.code else da < db
    end)
    return t
end

function M.vue(coeur)
    local textes = coeur.phrases(coeur:langue()).interface
    local v = { zones = zones(coeur, textes), contacts = {}, rumeurs = {}, trouvees = 0, elucidees = 0, autres = false }
    for genre, reglage in coeur.genres do
        if coeur:est_hote(genre) then
            continue
        elseif not coeur:dans_appli(genre) then
            v.autres = v.autres or not coeur.etat.reglages.coupes[genre]
            continue
        end
        local c, contact = coeur:contact(genre)
        local n, total = coeur:avancement(genre)
        local ligne = { id = genre, contact = c.id, nom = c.nom, type = contact.type, n = n }
        if coeur:est_astuce(genre) then
            v.elucidees += n
            table.insert(v.rumeurs, ligne)
        else
            v.trouvees += n
            ligne.total, ligne.couleur = total, reglage.couleur or "violet"
            table.insert(v.contacts, ligne)
        end
    end
    for _, liste in { v.contacts, v.rumeurs } do
        table.sort(liste, function(a, b)
            return a.nom < b.nom
        end)
    end
    return v
end

return M
