--!nonstrict
-- Tout le contenu : les paquets, et les phrases de Jason et de Lucia.
local Paquets = require("pistes_sms/paquets")

local M = {}

function M.charger()
    local d = Paquets.charger()
    d.phrases = function(langue: string)
        return require("pistes_sms/phrases_" .. langue)
    end
    d.credits = Paquets.credits
    return d
end

return M
