--!nonstrict
-- VISE accorde 64 Kio a chaque script. L'historique en demande plus : de petits scripts (pistes_sms_historique_*.luau)
-- pretent les leurs. Le mod leur parle par un evenement, et la reponse arrive avant que l'appel ne rende la main.
local M = {}

local function nom(n: number): string
    return "whispers.coffre." .. n
end

-- Cote coffre : repond au mod.
function M.ouvrir(n: number)
    vise.events.on(nom(n), function(d)
        if type(d) ~= "table" or d.reponse then
            return
        end
        local v = nil
        if d.quoi == "cles" then
            v = {}
            for _, cle in vise.storage.keys() do
                local texte = vise.storage.get(cle)
                v[cle] = if type(texte) == "string" then #texte else 0
            end
        elseif d.quoi == "lire" then
            v = vise.storage.get(d.cle)
        elseif d.quoi == "ecrire" then
            v = if d.v == nil then vise.storage.get(d.cle) == nil or vise.storage.remove(d.cle) == true else vise.storage.set(d.cle, d.v) == true
        end
        vise.events.emit(nom(n), { reponse = true, v = v })
    end)
end

-- Cote mod : l'interface que demande historique.luau.
function M.joindre(n: number)
    local recu, abonnement = nil, nil
    abonnement = vise.events.on(nom(n), function(d)
        if type(d) == "table" and d.reponse then
            recu = d
        end
    end)
    local function demander(d)
        recu = nil
        vise.events.emit(nom(n), d)
        return if recu then recu.v else nil
    end
    return {
        cles = function()
            return demander({ quoi = "cles" })
        end,
        lire = function(cle: string)
            return demander({ quoi = "lire", cle = cle })
        end,
        ecrire = function(cle: string, v: string?): boolean
            return demander({ quoi = "ecrire", cle = cle, v = v }) == true
        end,
        fermer = function()
            vise.events.off(abonnement)
        end,
    }
end

return M
