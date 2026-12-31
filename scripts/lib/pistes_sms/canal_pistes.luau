--!nonstrict
-- Canal "pistes" : l'appli du telephone, affichee par phone-kit. Voir l'interface dans coeur.luau.
--
-- La page demande, ce fichier repond : pistes.etat, pistes.conversation(id), pistes.repondre(id, choix),
-- pistes.regler(nom, valeur), pistes.gps(code, voulu), pistes.carnet, pistes.anciens(id, avant). Il previent la page par "pistes.change" ; elle redemande alors ce qu'elle montre.
-- Les demandes arrivent hors du tick, ou le jeu refuse ses fonctions : elles attendent tick().
local APPLI = "pistes"
local EXTRAIT = 160 -- lettres de la derniere bulle dans la liste
local TUILE = 1 -- seconde laissee a phone-kit pour poser son icone avant la notre
local SUIVI = 3 -- secondes entre deux mesures des distances, carnet ouvert
local RAPPEL = 30 -- secondes entre deux appels a phone-kit tant qu'il n'a pas repondu

local M = {}

-- o : annoncer(conversation, message) et montrer_envoi(personnage, texte), faits par le jeu ; journal(texte) ;
-- pastille(non_lus) : change l'icone de l'appli, rend false si c'est a refaire
function M.nouveau(o)
    local pret, appel = false, -math.huge
    local sur, vues, reglages = nil, {}, nil
    local attente = {}
    local pastille, depuis = nil, 0 -- ce que montre l'icone (nil : phone-kit vient de la poser)
    local ouverte = false
    local carnet, carnet_demande = nil, false -- le carnet pret pour la page, et s'il est en route
    local sur_carnet, mesure, distances = false, 0, ""

    local function demander(...)
        table.insert(attente, table.pack(...))
        return true
    end

    local function trouver(genre)
        for _, v in vues do
            if v.id == genre then
                return v
            end
        end
        return nil
    end

    local function pour_la_page(v)
        local messages = {} -- a droite, celui qu'on joue ; a gauche, le contact et l'autre personnage
        for _, m in v.messages do
            table.insert(messages, { n = m.n, de = m.de, nom = m.nom, moi = m.de == v.auteur, horloge = m.horloge, bulles = m.bulles, zone = m.zone, finie = m.finie })
        end
        return messages
    end

    local reponses = {}
    reponses["pistes.etat"] = function(page)
        if page ~= "carnet" or not sur_carnet then
            carnet = nil -- il date de la derniere visite
        end
        sur_carnet, mesure = page == "carnet", SUIVI
        local liste = {}
        for _, v in vues do
            local m = v.messages[#v.messages] -- aucun message : un contact a qui l'on peut demander une piste
            table.insert(liste, {
                id = v.id, contact = v.participants[1].id, nom = v.participants[1].nom, type = v.type, non_lus = v.non_lus, symboles = v.symboles,
                dernier = if m then { nom = m.nom, moi = m.moi, horloge = m.horloge, texte = o.extrait(m.bulles[#m.bulles], EXTRAIT) } else nil,
            })
        end
        return { conversations = liste, reglages = reglages }
    end
    reponses["pistes.conversation"] = function(genre)
        local v = trouver(genre)
        if not v then
            return false -- la page revient a la liste
        end
        if v.partiel then -- elle arrive en entier au prochain tick, et la page en est prevenue
            demander("regarder", genre)
            return { partiel = true }
        end
        if v.non_lus > 0 then
            demander("ouverte", genre)
        end
        local messages = pour_la_page(v)
        return { id = v.id, contact = v.participants[1].id, nom = v.participants[1].nom, participants = v.participants, symboles = v.symboles,
            messages = messages, choix = v.choix, cible = v.cible, pause = v.pause, ecrit = v.ecrit, auteur = v.auteur, suite = v.suite, debut = v.debut, epoque = v.epoque }
    end
    reponses["pistes.anciens"] = function(genre, avant) -- ils arrivent au prochain tick, par l'evenement du meme nom
        return demander("anciens", genre, avant)
    end
    reponses["pistes.carnet"] = function()
        local v = carnet
        if v then
            carnet = nil
            return v
        elseif not carnet_demande then -- les distances se lisent dans le jeu, au prochain tick ; la page en est prevenue
            carnet_demande = true
            demander("carnet")
        end
        return { partiel = true }
    end
    reponses["pistes.repondre"] = function(genre, choix)
        return demander("reponse", genre, choix)
    end
    reponses["pistes.gps"] = function(code, voulu)
        return demander("gps", code, voulu)
    end
    reponses["pistes.regler"] = function(nom, valeur)
        return demander("reglage", nom, valeur)
    end

    local abonnements = {
        vise.events.on("phone_kit.host", function(m)
            if type(m) ~= "table" then
                return
            elseif m.t == "gone" then
                pret = false
            elseif m.t == "apps" and type(m.list) == "table" then
                pret, pastille, depuis = false, nil, 0
                for _, a in m.list do
                    pret = pret or a.id == APPLI
                end
            end
        end),
        vise.events.on("phone_kit.to_host", function(m)
            if type(m) == "table" and (m.t == "open" or m.t == "close") then
                ouverte, sur_carnet = m.t == "open" and m.app == APPLI, false
            end
        end),
        vise.events.on("phone_kit.call", function(c)
            if type(c) ~= "table" or c.app ~= APPLI or not reponses[c.fn] then
                return
            end
            local ok, v
            if sur and reglages then
                ok, v = pcall(reponses[c.fn], table.unpack(if type(c.args) == "table" then c.args else {}))
            else
                ok, v = false, "le mod n'est pas pret"
            end
            if not ok then
                o.journal(tostring(c.fn) .. " : " .. tostring(v))
                v = tostring(v)
            end
            vise.events.emit("phone_kit.reply", { id = c.id, ok = ok, v = v })
        end),
    }

    local canal = { nom = "pistes", partiel = true, limites = { emojis = true }, nouveau = o.annoncer, envoi = o.montrer_envoi }

    function canal.utilisable(): boolean
        if not pret and vise.time.clock() - appel >= RAPPEL then
            appel = vise.time.clock()
            vise.events.emit("phone_kit.to_host", { t = "hello" }) -- phone-kit renvoie la liste de ses applis
        end
        return pret
    end

    function canal.brancher(f)
        sur = f
    end

    function canal.afficher(v, r)
        vues, reglages = v, r
        vise.events.emit("phone_kit.to_page", { name = "pistes.change" })
    end

    -- Une mesure de routine qui ne change rien ne redessine pas la page.
    function canal.carnet(v)
        local avant, voulu = distances, carnet_demande
        distances, carnet_demande = "", false
        for _, z in v.zones do
            distances ..= z.code .. (z.distance or "") .. ";"
        end
        if voulu or distances ~= avant then
            carnet = v
            vise.events.emit("phone_kit.to_page", { name = "pistes.change" })
        end
    end

    function canal.anciens(v)
        vise.events.emit("phone_kit.to_page", { name = "pistes.anciens", v = { id = v.id, avant = v.avant, debut = v.debut, messages = pour_la_page(v) } })
    end

    function canal.arreter()
        sur, attente, carnet, carnet_demande = nil, {}, nil, false
    end

    local function pastiller(dt: number)
        depuis += dt
        if not pret or not sur or depuis < TUILE then
            return
        end
        local non_lus = false
        for _, v in vues do
            non_lus = non_lus or v.non_lus > 0
        end
        if non_lus ~= pastille then
            if o.pastille(non_lus) == false then
                depuis = 0
            else
                pastille = non_lus
            end
        end
    end

    -- A appeler a chaque tick du jeu.
    function canal.tick(dt: number?)
        pastiller(dt or 0)
        if ouverte and sur_carnet and not carnet_demande then
            mesure -= dt or 0
            if mesure <= 0 then
                mesure = SUIVI
                demander("carnet")
            end
        end
        if #attente == 0 then
            return
        end
        local liste = attente
        attente = {}
        for _, a in liste do
            if sur then
                sur(table.unpack(a, 1, a.n))
            end
        end
    end

    function canal.fermer()
        for _, a in abonnements do
            vise.events.off(a)
        end
    end

    return canal
end

return M
