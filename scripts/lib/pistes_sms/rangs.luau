--!nonstrict
-- Une longue liste de pistes trouvees, en un bit par piste du registre : six fois moins de place que leurs codes.
-- Seulement au-dela de M.BEAUCOUP : en dessous, les versions d'avant la 0.22.0 savent encore relire la memoire et les
-- sauvegardes.
local M = {}

M.BEAUCOUP = 1500

local rangs, codes = {}, {}
local function registre()
    if #codes == 0 then
        local texte = require("pistes_sms/registre")
        for i = 1, #texte // 6 do
            codes[i] = string.sub(texte, 6 * i - 5, 6 * i)
            rangs[codes[i]] = i
        end
    end
end

-- Rend les bits, et les codes qui n'ont pas de rang. Sans bits quand la liste est courte : tous les codes sont alors dans
-- le reste.
function M.ranger(trouvees): (string?, { string })
    local n, reste = 0, {}
    for _ in trouvees do
        n += 1
    end
    if n <= M.BEAUCOUP then
        for code in trouvees do
            table.insert(reste, code)
        end
        return nil, reste
    end
    registre()
    local cases = buffer.create(math.ceil(#codes / 8))
    for code in trouvees do
        local rang = rangs[code]
        if rang then
            buffer.writebits(cases, rang - 1, 1, 1)
        else
            table.insert(reste, code)
        end
    end
    return buffer.tostring(cases), reste
end

-- L'inverse : ajoute a `trouvees` les pistes notees dans `bits`.
function M.relire(bits: string, trouvees)
    registre()
    local cases = buffer.fromstring(bits)
    for i = 1, math.min(#codes, #bits * 8) do
        if buffer.readbits(cases, i - 1, 1) == 1 then
            trouvees[codes[i]] = true
        end
    end
end

return M
