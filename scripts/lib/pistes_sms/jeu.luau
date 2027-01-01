--!nonstrict
-- Le jeu, vu par le coeur : l'interface `monde` decrite dans coeur.luau.
-- Tout passe par le tick : hors du tick, le jeu refuse ses fonctions.
-- Une fonction absente ou en erreur est notee une fois et vaut "je ne sais pas" : elle ne bloque rien.
local M = {}

local PERSONNAGES = { [0x072B3FF4] = "jason", [0xD058819F] = "lucia" } -- joaat("player_jason"), joaat("player_lucia")
local LANGUES = { [0xAA176149] = "fr", [0x08659ED8] = "en", [0xC15B10C4] = "es" } -- joaat du code de langue
local ZONE = 0xDE4F6F5C -- la zone de recherche violette du jeu, avec une loupe au centre
local BLANC = 0xFFFFFF
-- Couleurs prises dans la palette du jeu : il les adapte lui-meme a son mode daltonien. Quatre seulement, separees par leur
-- clarte autant que par leur teinte, et aucune de celles que le jeu reserve (rose : objectif, turquoise : itineraire).
-- Le violet est la couleur de depart de la zone.
local COULEURS = {
    prune = 0x308BFA24, -- joaat("COLOR_PURPLE_DARK")
    cuivre = 0xC7B4FD14, -- joaat("COLOR_ORANGE_DARK")
    blanc = 0x41DD2EAF, -- joaat("COLOR_WHITE")
}
-- Au centre de la zone, une icone du jeu lui-meme : on lui donne son nom, aucune image n'est copiee. Celles qu'il n'a
-- pas, ou qu'on n'a pas trouvees, sont dessinees par donnees/icones.py.
local ICONES = {
    carte = 0xE731E022, -- joaat("blip_ambient_collectible_card")
    meteorite = 0x4A9BC367, -- joaat("blip_ambient_collectible_meteorite")
    montre = 0x4979802D, -- joaat("blip_ambient_watch")
    lecture = 0x41CA9950, -- joaat("blip_ambient_collectible_magazine")
    bouteille = 0x66E25AD0, -- joaat("blip_ambient_collectible_bottle_message")
    flamant = "lib/pistes_sms/flamant.png",
    bombe = 0xB03608D1, -- joaat("blip_ambient_store_paynspray")
    photo = 0xA4B32D50, -- joaat("blip_ambient_collectible_photo_op")
    voiture = 0x5BDC4243, -- joaat("blip_ambient_car_sports")
    rencontre = 0xDD7C69A9, -- joaat("blip_ambient_together")
    arme = 0xA55522DB, -- joaat("blip_ambient_weapon")
    tresor = 0xB1CF5B6C, -- joaat("blip_ambient_treasure_chest")
    coffre = 0xCA2653D0, -- joaat("blip_ambient_safe")
    conteneur = 0xE8F2FEE8, -- joaat("blip_container")
    doublon = "lib/pistes_sms/doublon.png",
    ancre = "lib/pistes_sms/ancre.png",
    patte = "lib/pistes_sms/patte.png",
    echelle = "lib/pistes_sms/echelle.png",
    note = "lib/pistes_sms/note.png",
    fantome = "lib/pistes_sms/fantome.png",
    oeil = "lib/pistes_sms/oeil.png",
    code = "lib/pistes_sms/code.png",
    lune = "lib/pistes_sms/lune.png",
    rampe = "lib/pistes_sms/rampe.png",
    parachute = "lib/pistes_sms/parachute.png",
    lotus = "lib/pistes_sms/lotus.png",
    cible = "lib/pistes_sms/cible.png",
    poisson = "lib/pistes_sms/poisson.png",
    masque = "lib/pistes_sms/masque.png",
    maillot = "lib/pistes_sms/maillot.png",
    carton = "lib/pistes_sms/carton.png",
    inconnu = 0xDE210AAD, -- joaat("blip_ambient_unknown")
    ici = 0xD1D3320F, -- joaat("blip_attention")
    banque = 0x0C9D9A3A, -- joaat("blip_ambient_location_bank")
    bijoux = 0xBF2A6939, -- joaat("blip_ambient_store_jewelry")
    preteur = 0x67F9C427, -- joaat("blip_ambient_store_pawn")
    gang = 0x0189DFF4, -- joaat("blip_ambient_bag_weapon")
    epave = 0xF0FEEE5C, -- joaat("blip_ambient_collectible_underwater")
}
local DE_LOIN = 0xEECD11C8 -- visible sur la petite carte jusqu'a 300 m (releve par completionistVI)
-- Compteurs d'une mission : essais, fois terminee, meilleure medaille. Un seul au-dessus de zero suffit.
-- Lecture reprise de gtavimap_sync.luau (sizzlins, MIT) : { u32 compteur, u32 detail, u32 mission }.
local COMPTEURS = { 0x5A13AC35, 0x6F7F6305, 0x88B7A27F }
local OBTENUE = 0xBB8D6A51 -- joaat("kitcollected") : version unique d'une arme ou d'un vehicule, obtenue une fois
local BRAQUE, NETTOYE = 0x3CC7FBB1, 0x7B9F9321 -- { braque, lieu, histoire } et { nettoye, 0, operation de gang } : gtavimap_sync
local HISTOIRE = 0x5B5EEFFE -- joaat("story000") : les compteurs du mode histoire
local VISEE = "0x1BAF6545A8D34CFD" -- PED::GET_LOOTING_PICKUP_TARGET_ENTITY, sans nom dans VISE : ce que le personnage fouille
local FOUILLE = 0.25 -- secondes entre deux regards sur ce que le joueur fouille
local BROUILLARD = 0x36548962 -- la couche de brouillard de la carte, celle que les scripts du jeu donnent toujours (openRAGE)
local ARRIVEE = 50 -- metres : pour reconnaitre notre destination
local DEPLACEE = 3 -- metres : au-dela, le joueur en a choisi une autre
local SUR_PLACE = 15 -- metres : on est arrive, meme si le cercle est plus petit
-- Les trente tresors des epaves, un numero chacun (LootGoblinTracker, Leonida-Map-Tracker). Lequel est ou, personne ne
-- le sait : on compte seulement ceux qui sont pris.
local TRESORS = {
    0x82C98B2B, 0x6582624D, 0xEE45DF9F, 0xD6057100, 0xDF7CA845, 0x97B48F8B, 0x691FE532, 0xC138C2C1, 0x68E510EF, 0xAD2576D1,
    0xAB4A4EEB, 0xA2F04A0D, 0x28B6D5CB, 0x52B83662, 0xCB19EC97, 0x74265E93, 0x5E98F6BE, 0x2B67B3F1, 0x52CA3266, 0x653A219B,
    0x521B7E54, 0x0F8AC5DD, 0x6C8870A3, 0x2B02365A, 0x4254A188, 0xA539F30A, 0x2708959B, 0x2E399177, 0x6DAB17F2, 0xEED658E3,
}
local PRISE = 1 -- secondes laissees au jeu pour poser la destination
local PROLOGUE = 0x62131F35 -- toujours faite : dit si les compteurs repondent
-- Des missions obligatoires du chapitre 1. Une mission pas faite et un compteur muet se ressemblent : tant qu'aucune de
-- celles-ci n'est comptee, on ne sait pas ou en est l'histoire.
local DEBUT = { 0x03DA4607, 0x2D7D2164, 0xC8513199, 0x97628E9F, 0xF59BC26A }
local CREER = "MOBILE::_CREATE_MOBILE_PHONE_FOR_PED_WITH_PARAMS"
local RANGER = "MOBILE::_DESTROY_MOBILE_PHONE_FOR_PED"
local MODE = 9 -- la sortie de telephone employee par le jeu pour ses reponses automatiques

local REGARD, PRET, CARTE = 0.5, 5, 5 -- secondes
local CALME_SMS, CALME_GESTE = 10, 3 -- secondes sans combat ni poursuite
local GESTE, ECRITURE = 3, 1.5 -- le jeu garde le telephone 3 s ; le message part au milieu
local RETRAITS = 60 -- essais de retrait d'un cercle avant de le noter

-- o : journal(texte) ; armes = { armes, versions }, numeros a compter ; vise (remplace par les tests)
function M.nouveau(o)
    local vise = o.vise or vise
    local jeu = {}
    local signale = {}
    local ped, joueur_x, joueur_y, a_pied = nil, nil, nil, false
    local en_partie, calme, regard, carte = 0, 0, 0, 0
    local styles, images = {}, {} -- icone -> style de zone, image chargee
    local voulus, couleurs, icones, poses, a_retirer = {}, {}, {}, {}, {} -- voulus : code -> cercles ; poses : code -> { {id, x, y} }
    local ranger_dans = nil
    local vehicule, monte, montes = nil, nil, 0
    local cible, fouilles, fouille = nil, {}, 0
    local but, joueur_z = nil, 0 -- ou mene notre GPS
    local point, aveugle = nil, false -- le point que le jeu surveille pour nous ; aveugle : il ne sait pas le faire

    local function noter(cle, texte)
        if not signale[cle] then
            signale[cle] = true
            o.journal(texte)
        end
    end

    local function natif(nom, sig, ...)
        local ok, a, b, c = pcall(vise.native.call, nom, sig, ...)
        if not ok then
            noter(nom, nom .. " : " .. tostring(a))
            return nil
        end
        return a, b, c
    end

    local function reussit(nom, ...): boolean
        natif(nom, ...)
        return not signale[nom]
    end

    local function telephone_ouvert(): boolean
        local ok, v = pcall(vise.gameui.phone.is_open)
        return ok and v == true
    end

    -- Le point rouge du jeu, quand VISE sait l'allumer sur une appli ajoutee (app_dot, absent de la 0.9.7) : il change
    -- telephone en main. VISE le refuse a un script qui n'a pas pose la tuile : on la pose donc une fois, sous le nom et
    -- avec l'icone de phone-kit. "not_found" : jamais posee par nous, ou retiree depuis par phone-kit.
    -- Sans app_dot, on change l'image de l'icone. Sous le nom que phone-kit lui a
    -- donne, VISE remplace la tuile au lieu d'en ajouter une, mais seulement quand on ressort le telephone. Rediriger la cle
    -- de l'icone (picture_bind) ne change rien a la tuile deja a l'ecran : essaye en jeu le 22/12/2026.
    -- VISE refuse un meme fichier sous deux noms : l'icone normale garde celui que phone-kit lui a deja donne.
    local NOMS, icones = { icon = "pk_icon_pistes", icon_non_lus = "whispers_icon_non_lus" }, {}
    local tuile = nil

    local function poser(nom)
        icones[nom] = icones[nom] or assert(vise.gameui.picture_load("phone_kit/apps/pistes/" .. nom .. ".png", NOMS[nom]))
        return assert(vise.gameui.phone.app_add("pk_pistes", "Whispers", icones[nom]))
    end

    -- Rend false si rien n'a change : l'appelant recommence plus tard (VISE refuse par exemple pendant un changement de page).
    function jeu.pastille(non_lus: boolean): boolean
        local ok, erreur = pcall(function()
            local point = vise.gameui.phone.app_dot
            if not point then
                poser(if non_lus then "icon_non_lus" else "icon")
                return
            end
            local fait, raison = false, "not_found"
            if tuile then
                fait, raison = point(tuile, non_lus)
            end
            if not fait and raison == "not_found" then
                tuile = poser("icon")
                fait, raison = point(tuile, non_lus)
            end
            assert(fait, raison)
        end)
        if ok then
            o.journal(if non_lus then "pastille allumee" else "pastille eteinte")
        else
            noter("pastille", "pastille de l'icone : " .. tostring(erreur))
        end
        return ok
    end

    local function en_mission(): boolean
        local ok, v, pourquoi = pcall(vise.gameui.mission_flag)
        if not ok or v == nil then
            noter("mission", "mission inconnue : " .. tostring(if ok then pourquoi else v))
        end
        return ok and v == true
    end

    local function agite(): boolean
        return natif("ENTITY::IS_ENTITY_DEAD", "h->b", ped) == true
            or (natif("PLAYER::GET_PLAYER_WANTED_LEVEL", "h->i32", ped) or 0) > 0
            or natif("PED::IS_PED_SHOOTING", "h->b", ped) == true
            or natif("PED::IS_PED_IN_MELEE_COMBAT", "h->b", ped) == true
            or natif("PLAYER::IS_PLAYER_FREE_AIMING", "i32->b", 0) == true
    end

    -- Retient ou et dans quoi le joueur est monte. Le vehicule deja pris au chargement ne compte pas.
    local function regarder_vehicule()
        local v = if a_pied then nil else natif("PED::GET_VEHICLE_PED_IS_USING", "h,b->h", ped, false)
        v = if type(v) == "string" and vise.native.handle_valid(v) then v else false
        if v and vehicule ~= nil and v ~= vehicule and joueur_x then
            local modele = natif("ENTITY::GET_ENTITY_MODEL", "h->u64", v)
            local n = if type(modele) == "string" then tonumber(string.sub(modele, -8), 16) else nil
            if n then
                montes += 1
                monte = { n = montes, modele = n, x = joueur_x, y = joueur_y }
            end
        end
        vehicule = v
    end

    -- ------------------------------------------------------------ ce que le joueur voit

    local function ne_plus_voir()
        if point then
            natif("GRAPHICS::DESTROY_TRACKED_POINT", "i32->", point.id)
            point = nil
        end
    end

    -- Le jeu dit lui-meme si une boule est a l'ecran sans etre cachee. Il lui faut une image de preparation : le premier
    -- regard repond non. Une seule boule a la fois, rendue des qu'elle ne sert plus : leur nombre est limite.
    function jeu.visible(x: number?, y: number?, z: number?, rayon: number?): boolean?
        if point and (point.x ~= x or point.y ~= y) then
            ne_plus_voir()
        end
        if not x or not ped or aveugle then
            return nil
        end
        if not point then
            local id = natif("GRAPHICS::CREATE_TRACKED_POINT", "->u32")
            if type(id) ~= "number" or id <= 0 or id > 0x7FFFFFFF then
                aveugle = true
                noter("point", "le jeu ne surveille pas de point : un lieu secret demandera un arret sur place")
                return nil
            end
            point = { id = id, x = x, y = y }
            if not reussit("GRAPHICS::SET_TRACKED_POINT_INFO", "i32,v3,f32->", id, x, y, z, rayon) then
                aveugle = true
                ne_plus_voir()
                return nil
            end
            return false
        end
        local vu = natif("GRAPHICS::IS_TRACKED_POINT_VISIBLE", "i32->b", point.id)
        if type(vu) ~= "boolean" then
            aveugle = true
            ne_plus_voir()
            return nil
        end
        noter("vu" .. tostring(vu), "lieu secret, le jeu repond : " .. (if vu then "visible" else "pas visible"))
        return vu
    end

    local function regarder()
        local p = natif("PLAYER::PLAYER_PED_ID", "->h")
        ped = if type(p) == "string" and vise.native.handle_valid(p) then p else nil
        if not ped or natif("CAMERA::IS_SCREEN_FADED_OUT", "->b") == true then
            ped, en_partie, calme = nil, 0, 0
            ne_plus_voir()
            vehicule, cible = nil, nil
            return
        end
        en_partie += REGARD
        a_pied = natif("PED::IS_PED_ON_FOOT", "h->b", ped) == true
        jeu.cinematique = natif("ANIMSCENE::_IS_CUTSCENE_PLAYING", "->b") == true
        calme = if jeu.cinematique or agite() or en_mission() then 0 else calme + REGARD
        local x, y, z = natif("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
        if type(x) == "number" and type(y) == "number" then
            joueur_x, joueur_y, joueur_z = x, y, if type(z) == "number" then z else 0
        end
        regarder_vehicule()
    end

    -- ------------------------------------------------------------ cercles

    -- Ou en est un repere : "la", "parti", ou nil si le jeu ne repond pas. On regarde sa place, lisible partout.
    -- DOES_BLIP_EXIST et REMOVE_BLIP ne valent que sous le script du jeu qui a cree le repere, et VISE nous appelle sous
    -- plusieurs : s'y fier laissait des zones sur la carte jusqu'au redemarrage (retour d'un joueur, 01/01/2027).
    local function etat(c): string?
        local x, y = natif("MAP::GET_BLIP_COORDS", "i32->v3", c.id)
        local lue = type(x) == "number" and type(y) == "number"
        if lue and math.abs(x - c.x) < 5 and math.abs(y - c.y) < 5 then
            c.verifiable = true
            return "la"
        elseif c.verifiable then -- ailleurs : le numero a ete repris par un autre repere apres un chargement de partie
            return if lue then "parti" else nil
        end
        return if natif("MAP::DOES_BLIP_EXIST", "i32->b", c.id) == false then "parti" else "la"
    end

    local function decrocher(code)
        for _, c in poses[code] or {} do
            c.essais = 0
            table.insert(a_retirer, c)
        end
        poses[code] = nil
    end

    -- VISE fait une zone comme celle du jeu, avec une autre icone. Refusee, la zone garde la loupe, et on redemande a la suivante.
    local function ajouter(quoi: string, nom: string, options)
        local carte_vise = vise.gameui.map
        local ajout = carte_vise and carte_vise[quoi]
        if not ajout then
            return nil, "absent de VISE"
        end
        local ok, id, erreur = pcall(ajout, nom, options)
        if ok and type(id) == "number" and id ~= 0 then
            return id
        end
        return nil, tostring(if ok then erreur else id)
    end

    local function style_de(icone: string?): number
        local image = icone and ICONES[icone]
        if not icone or not image then
            return ZONE
        elseif styles[icone] then
            return styles[icone]
        end
        local erreur
        if type(image) == "string" then
            if not images[icone] then
                images[icone], erreur = ajouter("sprite_add", icone, { image = image, frame = "none" })
            end
            image = images[icone]
        end
        if image then
            styles[icone], erreur = ajouter("style_add", "zone_" .. icone, { parent = ZONE, sprite = image, sprite_color = BLANC })
        end
        if not styles[icone] then
            noter("icone", "icone " .. icone .. " refusee, loupe a la place : " .. tostring(erreur))
        end
        return styles[icone] or ZONE
    end

    local function cercle(style: number, z): number?
        local id = natif("MAP::BLIP_ADD_FOR_RADIUS", "u32,v3,f32,b->i32", style, z.x, z.y, z.z or 0, z.r, false)
        return if type(id) == "number" and id ~= 0 then id else nil
    end

    local function dessiner(code)
        decrocher(code)
        poses[code] = {}
        local style = style_de(icones[code])
        for _, z in voulus[code] do
            local id = cercle(style, z) or (style ~= ZONE and cercle(ZONE, z))
            if id then
                natif("MAP::BLIP_ADD_MODIFIER", "i32,u32->b", id, DE_LOIN)
                if COULEURS[couleurs[code]] then -- refusee, la zone reste violette
                    natif("MAP::_BLIP_OVERRIDE_COLOUR", "i32,b,u32->b", id, true, COULEURS[couleurs[code]])
                end
                for i = #a_retirer, 1, -1 do -- le jeu redonne ce numero : l'ancien repere n'est plus la
                    if a_retirer[i].id == id then
                        table.remove(a_retirer, i)
                    end
                end
                local c = { id = id, x = z.x, y = z.y }
                etat(c)
                table.insert(poses[code], c)
            else
                noter("cercle", "le jeu refuse un cercle")
            end
        end
    end

    -- Un repere reste en attente tant qu'il est la : il part quand VISE nous rappelle sous le script qui l'a cree.
    local function retirer_en_attente()
        for i = #a_retirer, 1, -1 do
            local c = a_retirer[i]
            local ou = etat(c)
            local fini = ou == "parti"
            if ou == "la" then
                c.essais += 1
                local b = buffer.create(4)
                buffer.writei32(b, 0, c.id)
                natif("MAP::REMOVE_BLIP", "buf->", b)
                fini = buffer.readi32(b, 0) == 0 -- le jeu efface le numero quand il a retire le repere
                if c.essais == RETRAITS and not fini then
                    noter("retrait", "un cercle tarde a partir, on continue")
                    fini = not c.verifiable -- rien ne dit que c'est encore le notre
                end
            end
            if fini then
                table.remove(a_retirer, i)
            end
        end
    end

    -- Charger une partie enleve tous les reperes de la carte : on les remet.
    local function verifier_carte()
        for code in voulus do
            local intact = poses[code] ~= nil
            for _, c in poses[code] or {} do
                intact = intact and etat(c) ~= "parti"
            end
            if not intact then
                dessiner(code)
            end
        end
    end

    function jeu.poser(code, cercles, couleur: string?, icone: string?)
        voulus[code], couleurs[code], icones[code] = cercles, couleur or "violet", icone
        if jeu.pret() then
            dessiner(code)
        end
    end

    function jeu.retirer(code)
        voulus[code], couleurs[code], icones[code] = nil, nil, nil
        decrocher(code)
    end

    -- ------------------------------------------------------------ etat

    function jeu.pret(): boolean
        return ped ~= nil and en_partie >= PRET
    end

    -- Fois ou la partie est revenue a l'ecran : au moins une de plus apres un chargement.
    local entrees, etait_pret = 0, false
    function jeu.entrees(): number
        return entrees
    end

    function jeu.disponible(): boolean
        return jeu.pret() and calme >= CALME_SMS and not telephone_ouvert() and not en_mission()
    end

    function jeu.personnage()
        return PERSONNAGES[natif("PLAYER::_GET_PLAYER_CHARACTER_HASH", "i32->u32", 0) or 0]
    end

    function jeu.langue()
        local v = natif("LOCALIZATION::GET_CURRENT_LANGUAGE", "->i32")
        return if type(v) == "number" then LANGUES[v % 0x100000000] else nil
    end

    local cle_compteur, valeur_compteur = buffer.create(12), buffer.create(8)
    local function lire_compteur(compteur: number, detail: number, sujet: number, sorte: string?)
        buffer.writeu32(cle_compteur, 0, compteur)
        buffer.writeu32(cle_compteur, 4, detail)
        buffer.writeu32(cle_compteur, 8, sujet)
        buffer.fill(valeur_compteur, 0, 0)
        local ok = natif("STATS::STAT_ID_GET_" .. (sorte or "INT"), "buf,buf->b", cle_compteur, valeur_compteur)
        if ok ~= true then
            return nil
        end
        return if sorte == "BOOL" then buffer.readu8(valeur_compteur, 0) else buffer.readi32(valeur_compteur, 0)
    end

    local function compteurs(mission: number)
        local t = {}
        for _, compteur in COMPTEURS do
            table.insert(t, lire_compteur(compteur, 0, mission) or -1) -- -1 : pas de reponse
        end
        return t
    end

    -- Pour le journal : la preuve que les compteurs marchent, sans rien dire des missions annexes.
    function jeu.essai_compteurs(): string
        return table.concat(compteurs(PROLOGUE), " ")
    end

    -- Le prologue est compte : les autres missions le sont aussi, et un compteur vide veut dire "pas faite".
    function jeu.missions_comptees(): boolean
        if jeu.pret() then
            for _, n in compteurs(PROLOGUE) do
                if n > 0 then
                    return true
                end
            end
        end
        return false
    end

    local function une_finie(missions): boolean
        for _, mission in missions do
            for i = 2, #COMPTEURS do -- pas le premier : un essai n'est pas une mission finie
                if (lire_compteur(COMPTEURS[i], 0, mission) or 0) > 0 then
                    return true
                end
            end
        end
        return false
    end

    function jeu.finie(missions): boolean?
        if not jeu.pret() then
            return nil
        elseif une_finie(missions) then
            return true
        end
        return if une_finie(DEBUT) then false else nil
    end

    -- Pour le journal : ou en est l'histoire, d'apres le jeu. etapes : voir astuces.luau
    function jeu.histoire(etapes): string
        local t = {}
        for _, missions in etapes do
            table.insert(t, tostring(jeu.finie(missions)))
        end
        return table.concat(t, " ")
    end

    local function obtenue(version: number): boolean
        return (lire_compteur(OBTENUE, version, HISTOIRE) or lire_compteur(OBTENUE, version, HISTOIRE, "BOOL") or 0) > 0
    end

    function jeu.trouvee(piste)
        if piste.m and jeu.pret() then
            for _, mission in piste.m do
                for _, n in compteurs(mission) do
                    if n > 0 then
                        return true
                    end
                end
            end
            return nil -- a zero, ou pas de reponse : le reperage du depart de mission prend le relais
        end
        if (piste.vol or piste.gang) and jeu.pret() then
            local n = if piste.vol then lire_compteur(BRAQUE, piste.vol, HISTOIRE) else lire_compteur(NETTOYE, 0, piste.gang)
            return if n then n > 0 else nil
        end
        if piste.k and jeu.pret() then
            return if obtenue(piste.k) then true else nil -- le joueur peut aussi l'avoir vue sans la prendre
        end
        if not piste.o or not jeu.pret() then
            return nil
        end
        local n = natif("COLLECTABLE::_COLLECTABLE_GET_NUM_FOUND", "u32->i32", piste.o)
        return if type(n) == "number" then n > 0 else nil
    end

    -- Combien de tresors d'epaves sont pris, et sur combien. nil si le jeu ne repond pas pour l'un d'eux.
    function jeu.tresors(): (number?, number)
        if not jeu.pret() then
            return nil, #TRESORS
        end
        local pris = 0
        for _, numero in TRESORS do
            local n = natif("COLLECTABLE::_COLLECTABLE_GET_NUM_FOUND", "u32->i32", numero)
            if type(n) ~= "number" then
                return nil, #TRESORS
            end
            pris += if n > 0 then 1 else 0
        end
        return pris, #TRESORS
    end

    local function additionner(fonction: string, familles)
        if not jeu.pret() then
            return nil
        end
        local total = 0
        for _, famille in familles do
            local n = natif(fonction, "u32,u32->i32", famille, 0)
            if type(n) ~= "number" then
                return nil
            end
            total += n
        end
        return total
    end

    -- Le jeu compte aussi les trouvailles par famille d'objets, sans dire lesquelles.
    function jeu.compte(familles)
        return additionner("COLLECTABLE::_COLLECTABLE_CATEGORY_GET_NUM_FOUND", familles)
    end

    function jeu.total(familles)
        return additionner("COLLECTABLE::_COLLECTABLE_CATEGORY_GET_COUNT", familles)
    end

    -- Ce que cette partie a deja accompli, en un nombre qui ne baisse jamais : il ne vaut zero qu'au tout debut.
    function jeu.temoin(familles)
        local n = additionner("COLLECTABLE::_COLLECTABLE_CATEGORY_GET_NUM_FOUND", familles)
        if n then
            return if jeu.missions_comptees() then n + 1 else n
        end
        return n
    end

    function jeu.statistique(numero: number)
        return if jeu.pret() then lire_compteur(numero, 0, HISTOIRE) else nil
    end

    -- Armes tenues au moins une fois, plus versions uniques obtenues.
    function jeu.armes()
        if not jeu.pret() or not o.armes then
            return nil
        end
        local n = 0
        for _, arme in o.armes.armes do
            local connue = natif("PLAYER::_GET_HAS_PLAYER_DISCOVERED_CHARACTER_NAME_SP", "i32,i32,u32->b", 0, 5, arme)
            if connue == nil then
                return nil
            end
            n += if connue then 1 else 0
        end
        for _, version in o.armes.versions do
            n += if obtenue(version) then 1 else 0
        end
        return n
    end

    function jeu.monte()
        return monte
    end

    -- ------------------------------------------------------------ fouille

    -- Le jeu dit ce que le personnage fouille, et si c'est vide. Un corps ne compte pas.
    local function regarder_fouille()
        if signale[VISEE] or signale["ENTITY::_IS_ENTITY_FULLY_LOOTED"] then
            return
        end
        -- Vide, ou disparu : un objet pose s'en va quand on le prend.
        if cible and (natif("ENTITY::DOES_ENTITY_EXIST", "h->b", cible.e) == false
            or natif("ENTITY::_IS_ENTITY_FULLY_LOOTED", "h->b", cible.e) == true) then
            table.insert(fouilles, { x = cible.x, y = cible.y })
            cible = nil
        end
        local e = natif(VISEE, "h->h", ped)
        if type(e) ~= "string" or not vise.native.handle_valid(e) or e == ped or (cible and cible.e == e) then
            return
        end
        cible = nil
        if natif("ENTITY::IS_ENTITY_A_PED", "h->b", e) == false and natif("ENTITY::_IS_ENTITY_FULLY_LOOTED", "h->b", e) == false then
            local x, y = natif("ENTITY::GET_ENTITY_COORDS", "h,b->v3", e, true)
            if type(x) == "number" and type(y) == "number" then
                cible = { e = e, x = x, y = y }
            end
        end
    end

    function jeu.fouilles()
        local t = fouilles
        fouilles = {}
        return t
    end

    -- ------------------------------------------------------------ GPS

    -- Comme "Definir la destination" sur la carte : le jeu trace son itineraire jusqu'a notre cercle. Ne pas passer par
    -- VISE::_START_GPS_ROUTE : il a fige puis ferme le jeu le 21/12/2026 (VISE 0.9.5). Sans cercle, l'epingle du jeu.
    local function vers_cercle(): boolean
        for _, cercles in poses do
            for _, c in cercles do
                if c.x == but.x and c.y == but.y then
                    return reussit("MAP::_PLAYER_ADD_ROUTE_TO_BLIP", "i32,i32->", 0, c.id)
                end
            end
        end
        return false
    end

    local function notre_destination(): boolean
        if natif("MAP::IS_WAYPOINT_ACTIVE", "->b") ~= true then
            return false
        end
        local x, y = natif("MAP::_GET_WAYPOINT_COORDS", "->v3")
        if type(x) ~= "number" or type(y) ~= "number" then
            return false
        end
        -- Le jeu peut la poser un peu a cote. Une fois en place, on retient ou : le joueur peut en choisir une tout pres.
        local ou, marge = but.posee or but, if but.posee then DEPLACEE else ARRIVEE
        local oui = math.abs(x - ou.x) < marge and math.abs(y - ou.y) < marge
        if oui and not but.posee and but.depuis >= PRISE then
            but.posee = { x = x, y = y }
        end
        return oui
    end

    local function arreter()
        if but and notre_destination() then -- une destination choisie par le joueur reste
            natif("MAP::SET_WAYPOINT_OFF", "->")
        end
        but = nil
    end

    -- Vers x, y ; sans rien, on arrete. On est arrive au bord du cercle de rayon r. Parti de l'interieur, a mi-chemin.
    function jeu.guider(x: number?, y: number?, r: number?): boolean
        arreter()
        if x and y then
            local d = if joueur_x then math.sqrt((x - joueur_x) ^ 2 + (y - joueur_y) ^ 2) else math.huge
            but = { x = x, y = y, r = math.min(math.max(r or ARRIVEE, SUR_PLACE), d / 2), depuis = 0 }
            local cercle = vers_cercle()
            if not cercle then
                natif("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", x, y, joueur_z, 0)
            end
            o.journal("GPS : " .. if cercle then "destination sur le cercle" else "pas de cercle, epingle posee")
        end
        return true
    end

    -- Faux quand on est arrive, ou quand la destination a change (le joueur, un chargement de partie).
    function jeu.guide(): boolean
        if not but then
            return false
        elseif joueur_x and (but.x - joueur_x) ^ 2 + (but.y - joueur_y) ^ 2 <= but.r ^ 2 then
            arreter()
        elseif but.depuis >= PRISE and not notre_destination() then
            but = nil
        end
        return but ~= nil
    end

    local function suivre(dt: number)
        if but then
            but.depuis += dt
        end
    end

    function jeu.horloge()
        local h, m = natif("CLOCK::GET_CLOCK_HOURS", "->i32"), natif("CLOCK::GET_CLOCK_MINUTES", "->i32")
        return if type(h) == "number" and type(m) == "number" then string.format("%02d:%02d", h, m) else nil
    end

    jeu.en_mission = en_mission

    function jeu.position()
        return joueur_x, joueur_y, joueur_z
    end

    -- Ce point est-il sorti du brouillard de la carte ? nil si le jeu ne sait pas le dire. Lecture seule.
    function jeu.decouvert(x: number, y: number): boolean?
        if not jeu.pret() then
            return nil
        end
        local v = natif("MAP::_IS_LOCATION_REVEALED_IN_FOW_AREA", "v3,u32->b", x, y, 0, BROUILLARD)
        return if type(v) == "boolean" then v else nil
    end

    function jeu.a_pied(): boolean
        return a_pied
    end

    function jeu.en_vehicule(): boolean
        return vehicule ~= nil and vehicule ~= false
    end

    jeu.telephone_ouvert = telephone_ouvert

    -- ------------------------------------------------------------ geste

    function jeu.geste()
        if ranger_dans or not jeu.pret() or calme < CALME_GESTE or telephone_ouvert() or en_mission()
            or natif("PED::IS_PED_ON_FOOT", "h->b", ped) ~= true
            or natif("ENTITY::IS_ENTITY_IN_WATER", "h->b", ped) ~= false
            or natif("PED::IS_PED_RUNNING_MOBILE_PHONE_TASK", "h,b->b", ped, false) ~= false then
            return
        end
        local b = buffer.create(256) -- le jeu n'en remplit que le premier champ
        buffer.writeu32(b, 0, MODE)
        if reussit(CREER, "h,buf->", ped, b) then
            ranger_dans = GESTE
        end
    end

    -- Le message s'affiche quand le personnage a eu le temps de l'ecrire.
    function jeu.delai_envoi(): number
        return if ranger_dans then ECRITURE else 0
    end

    local function ranger()
        if not ped then
            return -- ecran noir : on le rangera au retour
        end
        ranger_dans = nil
        -- Si le joueur a ouvert son telephone entre-temps, il est a lui : on n'y touche plus.
        if not telephone_ouvert() then
            natif(RANGER, "h,b,b->", ped, false, false)
        end
    end

    -- ------------------------------------------------------------ tick

    function jeu.tick(dt: number)
        regard -= dt
        if regard <= 0 then
            regard = math.max(0, regard + REGARD)
            regarder()
            if jeu.pret() ~= etait_pret then
                etait_pret = not etait_pret
                entrees += if etait_pret then 1 else 0
            end
        end
        if ranger_dans then
            ranger_dans -= dt
            if ranger_dans <= 0 or telephone_ouvert() then
                ranger()
            end
        end
        suivre(dt)
        fouille -= dt
        if fouille <= 0 and a_pied and jeu.pret() then
            fouille = FOUILLE
            regarder_fouille()
        end
        if jeu.pret() then
            retirer_en_attente()
            carte -= dt
            if carte <= 0 then
                carte = CARTE
                verifier_carte()
            end
        end
    end

    function jeu.nettoyer()
        arreter()
        ne_plus_voir()
        if ranger_dans then
            ranger()
        end
        for code in table.clone(voulus) do
            jeu.retirer(code)
        end
        retirer_en_attente()
    end

    return jeu
end

return M
