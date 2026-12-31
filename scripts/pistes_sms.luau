--!nonstrict
-- Whispers (pistes par SMS). Le contenu vient des paquets, voir paquets.luau.
-- Ce fichier relie le coeur du mod, le jeu, l'appli du telephone et l'encart des SMS.
local Coeur = require("pistes_sms/coeur")
local Canal = require("pistes_sms/canal_pistes")
local Coffre = require("pistes_sms/coffre")
local Donnees = require("pistes_sms/donnees")
local Encart = require("pistes_sms/encart")
local Jeu = require("pistes_sms/jeu")
local Texte = require("pistes_sms/texte")

local EXTRAIT = 120 -- lettres montrees dans l'encart ; le message entier est dans l'appli

local COFFRES = 2 -- pistes_sms_historique_1.luau et _2 : la place des anciens messages

local BLOC = "Pistes par SMS" -- nom de notre bloc dans les sauvegardes du jeu ; en changer perdrait les anciens

local coeur, canal, arrete, relance = nil, nil, false, false
local coffres = {}
for n = 1, COFFRES do
    coffres[n] = Coffre.joindre(n)
end

local function journal(texte: string)
    vise.log("[pistes] " .. texte)
end

local jeu = Jeu.nouveau({ journal = journal, armes = require("pistes_sms/donnees/armes") })
local encart = Encart.nouveau() -- nil s'il tombe en panne : les notifications du jeu prennent le relais

local function montrer(e)
    e.texte = Texte.extrait(Texte.sans_emojis(e.texte), EXTRAIT)
    if encart then
        encart.ajouter(e)
    else
        pcall(vise.gameui.notice, "tip", e.nom, e.texte, nil, 7)
    end
end

local attente = Encart.attente(montrer, function(id)
    return (coeur.etat.non_lus[id] or 0) > 0
end)

local function demarrer()
    canal = Canal.nouveau({
        annoncer = function(conversation, message)
            attente.recevoir(conversation.id, { nom = message.nom, texte = message.texte,
                portrait = Encart.image(conversation.participants[1].id, coeur.etat.reglages.portraits) }, jeu.telephone_ouvert())
        end,
        montrer_envoi = function(personnage, texte)
            if not jeu.telephone_ouvert() then
                montrer({ nom = if personnage == "jason" then "Jason" else "Lucia", texte = texte, moi = true, delai = jeu.delai_envoi() })
            end
        end,
        pastille = jeu.pastille,
        extrait = Texte.extrait,
        journal = journal,
    })
    local d = Donnees.charger()
    return Coeur.nouveau({
        pistes = d.pistes, contacts = d.contacts, textes = d.textes, phrases = d.phrases, genres = d.genres, credits = d.credits,
        monde = jeu, canaux = { canal },
        lire = function(cle)
            return vise.storage.get(cle)
        end,
        ecrire = function(cle, valeur)
            return relance or vise.storage.set(cle, valeur) == true
        end,
        coffres = coffres,
        partie = if vise.gameui.save_get then {
            lire = function()
                return vise.gameui.save_get(BLOC)
            end,
            ecrire = function(chargement, bloc)
                return vise.gameui.save_set(BLOC, chargement, bloc) == true
            end,
        } else nil,
        maintenant = function()
            return vise.time.now()
        end,
        hasard = math.random,
        journal = journal,
    })
end

local function pas(dt: number)
    jeu.tick(dt)
    if not coeur then
        if jeu.pret() then
            coeur = demarrer()
            journal("pret, Whispers " .. require("pistes_sms/version"))
            journal("compteurs du prologue (essais, fois terminee, medaille) : " .. jeu.essai_compteurs())
            journal("histoire (chapitre 2, preteurs, chapitre 3, banques) : " .. jeu.histoire(require("pistes_sms/astuces").etapes))
        end
        return
    end
    canal.tick(dt)
    if jeu.pret() then -- le temps du mod s'arrete pendant un chargement
        coeur:tick(dt)
        attente.tick(jeu.telephone_ouvert())
    end
    if not encart then
        return
    elseif jeu.telephone_ouvert() then
        encart.vider()
    elseif jeu.pret() and not jeu.cinematique then
        local ok, erreur = pcall(encart.tick, dt, not jeu.a_pied())
        if not ok then
            encart = nil
            journal("encart : " .. tostring(erreur))
        end
    end
end

local function fermer()
    if canal then
        canal.fermer()
    end
    for _, c in coffres do
        c.fermer()
    end
    pcall(jeu.nettoyer)
end

vise.on_tick(function(dt: number)
    if arrete then
        return
    end
    local ok, erreur = pcall(pas, dt)
    if not ok then -- une panne arrete le mod proprement, sans gener le jeu
        arrete = true
        journal("arret apres une erreur : " .. tostring(erreur))
        fermer()
    end
end)

vise.on_unload(function(raison: string)
    relance = raison == "reload" -- la nouvelle version tient deja la memoire
    if coeur and not arrete then
        pcall(coeur.arreter, coeur)
    end
    fermer()
end)
