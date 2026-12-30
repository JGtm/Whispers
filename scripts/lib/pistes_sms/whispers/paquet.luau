--!nonstrict
-- Nos personnages. Rita Calloway, Wendell Pike, Dex Malloy et Odette Quill lancent des rumeurs (astuces.luau, rumeurs.luau) ;
-- The Host accueille le joueur (hote.luau). Les autres ont un dossier et des pistes a eux : fiche.luau (id, nom, regles), lieux.luau
-- (genere par donnees/solo.py), <langue>.luau (dont contact) et indices_<langue>.luau, un texte par lieu.
local Astuces = require("pistes_sms/astuces")
local Hote = require("pistes_sms/hote")

local M = { langues = { fr = true, en = true }, contacts = { "bev", "tamsin", "dana", "emmett", "harlan", "auguste", "idris", "thuy", "theo", "vicente" } }

M.genres = {
    rita = { couleur = "blanc", astuce = true }, wendell = { couleur = "blanc", astuce = true },
    dex = { couleur = "blanc", astuce = true }, odette = { couleur = "blanc", astuce = true },
    host = { hote = true },
}

M.credits = {
    titre = "Whispers",
    fr = { "Bev Tackett, Tamsin Rahimi, Dana Quiroga, Emmett Frost, Harlan Mensah, Auguste Pell, Idris Haddad, Thuy Landry, Theo Monroe, Vicente Arroyo, Rita Calloway, Wendell Pike, Dex Malloy et Odette Quill ont été créés pour ce mod. Leurs portraits sont générés par IA. Lieux de leurs pistes et de leurs rumeurs : Side Mission Markers, de Peron (licence MIT), VISE (licence MIT) et Open GTA 6 Map (licence CC BY 4.0, sélection adaptée)." },
    en = { "Bev Tackett, Tamsin Rahimi, Dana Quiroga, Emmett Frost, Harlan Mensah, Auguste Pell, Idris Haddad, Thuy Landry, Theo Monroe, Vicente Arroyo, Rita Calloway, Wendell Pike, Dex Malloy and Odette Quill were made for this mod. Their portraits are AI-generated. Locations of their leads and rumors: Side Mission Markers, by Peron (MIT license), VISE (MIT license) and Open GTA 6 Map (CC BY 4.0 license, adapted selection)." },
    es = { "Bev Tackett, Tamsin Rahimi, Dana Quiroga, Emmett Frost, Harlan Mensah, Auguste Pell, Idris Haddad, Thuy Landry, Theo Monroe, Vicente Arroyo, Rita Calloway, Wendell Pike, Dex Malloy y Odette Quill se crearon para este mod. Sus retratos están generados por IA. Lugares de sus pistas y rumores: Side Mission Markers, de Peron (licencia MIT), VISE (licencia MIT) y Open GTA 6 Map (licencia CC BY 4.0, selección adaptada)." },
}

function M.donnees()
    local d = { pistes = {}, contacts = { host = Hote.contact } }
    for contact, liste in Astuces.pistes do
        d.pistes[contact], d.contacts[contact] = liste, Astuces.contacts[contact]
    end
    for _, contact in M.contacts do
        local dossier = "pistes_sms/whispers/" .. contact .. "/"
        local fiche, langues = require(dossier .. "fiche"), {}
        for langue in M.langues do
            langues[langue] = require(dossier .. langue).contact
            langues[langue].variable = true
        end
        langues.es = langues.en
        d.pistes[contact], d.contacts[contact] = require(dossier .. "lieux"), { id = fiche.id, nom = fiche.nom, langues = langues }
    end
    d.textes = function(langue: string, contact: string)
        if Astuces.textes[langue][contact] then
            return Astuces.textes[langue][contact]
        end
        return require("pistes_sms/whispers/" .. contact .. "/indices_" .. (if M.langues[langue] then langue else "en"))
    end
    return d
end

return M
