-- Ce qui lie un message au precedent, en francais. Le choix se fait dans coeur.luau, voir "echanges".
-- accepte : le personnage repond a une piste qui finit par une question. Doit convenir a toutes.
-- jour : mots a ne pas dire la nuit. salut : formule reservee a certaines heures.
-- suite : le personnage reclame la piste suivante ; encore : ce que le contact repond.
-- Par contact : rire, emu, choc, fier = un mot selon le ton du personnage, reconnu aux mots de tons.
-- reponses = { ce qu'il a dit, ce que le contact repond }.
-- apres[n] = ce que le personnage repond a la n-ieme reaction du contact. evite : sujets deja regles, qui excluent cette
-- reaction. parfois : une fois sur deux seulement.
return require("pistes_sms/paquets").suites({
    accepte = {
        jason = { "Je vais voir ça.", "OK, j'y vais.", "Ça marche, je passe voir.", "Je m'en occupe.", "Bouge pas, je vais voir.", "OK, je regarde et je te redis." },
        lucia = { "J'y vais. T'as intérêt à avoir raison.", "OK, là ça m'intrigue. J'y vais.", "Je suis déjà en route.", "Bon, t'as gagné, je vais voir.", "J'y vais. Si c'est nul, tu vas m'entendre râler.", "OK. Je te raconte après." },
    },
    jour = { "journée", "Journée", "trop beau", "sieste", "☀️" },
    salut = { motif = "Bonjour", de = 5, a = 18 },
    suite = { "Suivant ?", "le suivant", "on recommence", "d'autres comme ça" },
    encore = { "J'en ai d'autres, ne t'en fais pas.", "La suite arrive, promis.", "Il m'en reste, je te fais signe.", "Tu en veux encore, toi ! Bientôt." },
    encore_vous = { "J'en ai d'autres, ne vous en faites pas.", "La suite arrive, promis.", "Il m'en reste, je vous fais signe.", "Vous en voulez encore ! Bientôt." },
    tons = { -- mots qui disent le ton du personnage, du plus precis au plus vague : fier, emu, choc, rire
        fier = { "De rien", "Facile, en vrai", "suis trop forte", "Jason aurait mis", "mérité un verre", "premier coup", "au poignet" },
        emu = { "magnifique", "belle", "J'adore", "lu debout", "de là-haut", "un bien fou" },
        choc = { "eu peur", "bizarre", "Drôle d'endroit" },
        rire = { "rigolé", "ridicule", "Devine qui", "toute seule", "C'était marrant", "regardée tout le long", "je te jure" },
    },
    -- presente : premier message d'un contact, avant sa premiere piste ; enchante, mefiant : ce que le personnage repond.
    enchante = {
        jason = { "OK, c'est noté. Merci.", "Bien reçu. On regardera.", "J'enregistre ton numéro.", "Ça marche. On verra ce qu'on peut faire.", "OK. Écris quand tu veux.", "Ça roule. Envoie quand t'as un truc." },
        lucia = { "OK, toi je t'aime bien. Je garde ton numéro.", "Enfin quelqu'un d'intéressant dans ce téléphone.", "C'est noté. Jason fait semblant de râler, fais pas gaffe.", "Ça tombe bien, je m'ennuyais à mourir.", "Je t'enregistre. Me fais pas regretter.", "On est curieux, nous. Envoie ce que t'as." },
    },
    mefiant = {
        jason = { "OK. C'est bizarre, mais OK.", "C'est noté. Je crois.", "Si tu le dis.", "On verra bien. Je garde ton numéro." },
        lucia = { "Je sais pas qui t'es, mais continue.", "C'est super louche. J'adore.", "OK, on dirait le début d'un mauvais film.", "Je t'ai jamais filé mon numéro. Bref, je t'écoute." },
    },
    surprise = { -- le joueur a pris une carte que le contact n'avait pas indiquee
        jason = { "J'ai trouvé une carte. Tu m'en avais pas parlé, de celle-là.", "Je suis tombé sur une carte. Je me suis dit que ça t'intéresserait.", "Je viens de ramasser une carte. Rien à voir avec tes indices.", "J'ai une carte de plus. Je la cherchais même pas." },
        lucia = { "Devine qui vient de trouver une carte sans aide.", "J'ai une carte, et je te dois rien cette fois.", "Je suis tombée sur une carte. Comme ça, en passant.", "Une carte ! Et j'ai même pas eu besoin de toi." },
    },
    a_plus = { -- reponse a un au revoir
        jason = { "À plus. Merci encore.", "À la prochaine.", "Ça marche, à plus tard.", "OK, on reste en contact.", "À plus. Fais attention à toi.", "Tu sais où me trouver." },
        lucia = { "À plus. Garde-moi les meilleures.", "OK, file. On se reparle.", "À la prochaine. T'as mon numéro, sers-t'en.", "Quand tu veux, je m'ennuie vite.", "Allez, à plus. Sois sage.", "Je file aussi, j'ai un truc sur le feu." },
    },
    adieu = { -- le contact n'a plus rien du tout
        jason = { "C'était un plaisir. Merci pour tout.", "Merci pour tout. Vraiment.", "On a fait du bon boulot, tous les deux.", "OK. Prends soin de toi.", "Ça va me manquer, je crois." },
        lucia = { "Déjà fini. Bon, j'avoue, c'était cool.", "On faisait une sacrée équipe. Le dis à personne.", "Tu vas me manquer. Un peu. T'emballe pas.", "Merci pour tout, sérieux. Prends soin de toi.", "Si y en a une qui te revient, t'as intérêt à m'écrire." },
    },
    -- Fin d'echange. ecrira : il promet d'ecrire, donc jamais avec la frequence "Sur demande". dispo : il reste joignable.
    au_revoir = {
    },
    presente = {
        dex = {
            "On ne se connaît pas. Moi, c'est Dex. Enfin, disons Dex.\nJe conduisais pour des gens, avant. Maintenant, j'écoute. Je vous préviens quand un endroit mérite une visite.",
            "Dex Malloy, renseignements en tout genre.\nJe ne balance personne, je partage. Nuance. Si on vous demande d'où ça vient, vous l'avez rêvé. 🤫",
        },
        odette = {
            "Ah, vous voilà ! Odette Quill, plongeuse pendant quarante ans, bavarde depuis toujours. 🌊\nJ'ai vu des choses énormes ! Mes genoux ne suivent plus, alors je vous raconte et vous allez voir.",
            "C'est Odette ! La vieille dame au masque de plongée, sur le ponton.\nJ'ai des histoires d'épaves et de merveilles plein la tête. On dit que j'exagère. C'est faux, dix mille fois faux ! 😄",
        },
        rita = {
            "Coucou mes chéris ! C'est Rita, du bar 🍸\nVous ne me connaissez pas, mais moi j'ai entendu parler de vous. En bien ! Surtout en bien.\nJe vous raconte des choses de temps en temps. Ça sort pas d'ici.",
            "Rita Calloway. Le bar, c'est moi. Les potins, c'est mes clients.\nJe garde tout pour moi, sauf ce que je répète. Vous allez m'adorer 😘",
        },
        wendell = {
            "Ce message n'existe pas.\nVous pouvez m'appeler Wendell. Ou pas. J'émets la nuit, sur une fréquence qu'ils n'ont pas trouvée. 📻\nJe vous dirai ce que je capte.",
            "Ne cherchez pas comment j'ai eu ce numéro.\nWendell. Radio libre. Vous écoutez, je parle, et personne n'a rien vu.",
        },
    },
}, "fr")
