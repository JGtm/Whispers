--!nonstrict
-- The Host, l'administrateur de Whispers. Personne ne sait qui c'est : il a le logo de l'appli pour portrait.
-- Il ecrit une seule fois : un mot d'accueil, puis ce que le suivi fait aux sauvegardes. Le joueur garde ce suivi ou le coupe.
local M = {}

M.contact = { id = "host", nom = "The Host", langues = {
    fr = { type = "Administration", role = "Administrateur du club" },
    en = { type = "Admin", role = "Club admin" },
    es = { type = "Administración", role = "Administrador del club" },
} }

-- accueil, suivi : ses deux messages. reponses : ce que le personnage peut envoyer. suites : ce qu'il repond ensuite.
M.textes = {
    fr = {
        accueil = "Bienvenue chez Whispers. Ici, des gens bien renseignés te glissent des pistes.\nFréquence, contacts, taille des zones : tout se règle en haut à droite de l'appli.",
        suivi = "Une chose à savoir. Pour que tes trouvailles suivent ta partie, j'ajoute une petite note dans tes sauvegardes.\nC'est actif d'office, l'expérience est meilleure comme ça. Mais ça peut entrer en conflit avec une mise à jour du jeu ou un autre mod.\nPar prudence, garde une copie de tes sauvegardes. Ça te va ?",
        reponses = {
            jason = { compris = "Compris.", couper = "Coupe le suivi." },
            lucia = { compris = "OK, au moins t'es honnête. On garde.", couper = "Coupe le suivi, je préfère pas prendre le risque." },
        },
        suites = {
            compris = "Parfait. Si tu changes d'avis, c'est dans les réglages.",
            couper = "C'est coupé. Je n'ajoute plus rien à tes sauvegardes. Tu peux remettre le suivi dans les réglages.",
        },
    },
    en = {
        accueil = "Welcome to Whispers. People in the know will slip you leads here.\nFrequency, contacts, area size: it's all in the settings, top right of the app.",
        suivi = "One thing you should know. To make your finds follow your game, I add a small note to your saves.\nIt's on by default, because it plays better that way. But it could clash with a game update or another mod.\nTo be safe, keep a copy of your saves. You good with that?",
        reponses = {
            jason = { compris = "Got it.", couper = "Turn tracking off." },
            lucia = { compris = "Okay, at least you're honest. Keep it on.", couper = "Turn tracking off, I'd rather not risk it." },
        },
        suites = {
            compris = "Perfect. If you change your mind, it's in the settings.",
            couper = "It's off. I won't add anything else to your saves. You can turn tracking back on in the settings.",
        },
    },
    es = {
        accueil = "Te damos la bienvenida a Whispers. Aquí, gente bien informada te pasa pistas.\nFrecuencia, contactos, tamaño de las zonas: todo se ajusta arriba a la derecha de la app.",
        suivi = "Una cosa que debes saber. Para que tus hallazgos sigan tu partida, añado una pequeña nota a tus guardados.\nEstá activo por defecto, porque así se juega mejor. Pero puede chocar con una actualización del juego o con otro mod.\nPor prudencia, guarda una copia de tus partidas. ¿Te parece bien?",
        reponses = {
            jason = { compris = "Entendido.", couper = "Desactiva el seguimiento." },
            lucia = { compris = "OK, al menos hablas claro. Déjalo activo.", couper = "Desactiva el seguimiento, prefiero no arriesgarme." },
        },
        suites = {
            compris = "Perfecto. Si cambias de idea, está en los ajustes.",
            couper = "Desactivado. No añado nada más a tus guardados. Puedes volver a activarlo en los ajustes.",
        },
    },
}

return M
