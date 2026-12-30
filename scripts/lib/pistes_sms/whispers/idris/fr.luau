-- Idris Haddad, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Ciel et silence", role = "Boulanger de nuit",
        debuts = { "Je sors du fournil.", "La première fournée est au four, j'ai dix minutes.", "J'étais dans la cour, à regarder en l'air.", "Il fait bon dehors, cette nuit.", "J'ai regardé ma liste en pétrissant." },
        fins = { "Vas-y tranquillement.", "Mange quelque chose avant.", "Le ciel est dégagé ce soir.", "Tu me raconteras, je suis debout.", "Ne cours pas." },
        reactions = { "Ah, je suis content.", "Merci d'avoir fait le chemin pour moi.", "Bien. Je vais y penser toute la nuit.", "C'est bien, ça. Je te garde un pain.", "Je le savais, que tu y arriverais.", "Bon. Ça fait plaisir." },
    },
    voix = {
        tics = { "J'ai de la farine jusque dans le téléphone.", "Je me suis encore brûlé, rien de grave.", "Il est 4 heures et j'ai envie de chanter.", "Le levain est de mauvaise humeur aujourd'hui.", "J'ai dormi trois heures, le voisin perçait un mur.", "Un chat m'attend devant la porte tous les matins. Il n'aime même pas le pain." },
        encore = { "Tu en as vu plus que moi, maintenant.", "Tu prends ton temps et ça marche, tu vois.", "J'ai accroché une carte au-dessus du pétrin. Elle se remplit.", "Tu devrais dormir un peu, aussi.", "Je parle de toi aux clients. Sans dire ton nom.", "Tu as de la patience. C'est rare." },
        lot = { "J'en ai toute une fournée.", "Longue nuit. J'ai tout noté pour toi.", "Voilà ce que j'ai, prends-les une par une.", "J'ai retrouvé ma liste sous un sac de farine." },
        epuise = { "Je n'ai rien vu tomber, ces temps-ci.", "Le ciel est couvert depuis des jours.", "Plus rien pour ce soir. Repose-toi.", "Laisse-moi quelques nuits, que ma liste se remplisse." },
    },
    jason = {
        meteorites = { "J'ai la pierre.", "Trouvée. Elle est encore tiède, ou alors c'est mes mains.", "Je l'ai. C'est plus lourd que ça en a l'air.", "C'est bon, je l'ai ramassée.", "Trouvée. Ça vient vraiment de là-haut ?", "Je l'ai. Elle brille dans le coffre, c'est bizarre.", "Ok, elle est dans le sac.", "Je l'ai. Merci pour l'endroit, Idris." },
        meditation = { "J'y suis resté un moment. Ça fait du bien.", "Fait. J'ai presque pas pensé au boulot.", "C'est fait. C'était calme.", "J'ai fermé les yeux dix minutes. Je crois que j'ai dormi.", "Ok, je me suis assis. T'avais raison.", "C'est bon. J'ai regardé autour de moi, c'est tout.", "J'y suis allé. J'avais besoin de ça.", "C'est fait. J'ai mal aux genoux mais ça va." },
    },
    lucia = {
        meteorites = { "Je l'ai ! J'ai un bout d'étoile dans la poche !", "Trouvée. J'ai pensé à quelque chose très fort, je dis pas quoi.", "Elle est trop belle, je vais en faire un collier.", "Je l'ai. Jason dit que c'est un caillou. Il comprend rien.", "Trouvée ! Dis, c'est pas radioactif au moins ?", "Hop, dans mon sac, avec le rouge à lèvres.", "Je l'ai ! T'imagines tout le chemin qu'elle a fait ?", "Trouvée. Elle me regarde. Je te jure." },
        meditation = { "J'ai rien dit pendant dix minutes. Record battu.", "C'était beau, Idris. J'ai eu les larmes aux yeux.", "Fait. J'ai respiré et tout, une vraie pro.", "J'ai fermé les yeux et j'ai pensé à ma mère.", "C'est fait. Y a un moustique qui m'a gâché la fin.", "Ok, je me sens toute légère.", "J'ai tenu ! Bon, j'ai regardé mon téléphone une fois.", "J'y retourne demain. Tu m'as convertie." },
    },
    au_revoir = {
        ecrira = { "Je t'écris si je vois quelque chose.", "Le four sonne, je te laisse.", "À bientôt. Je retourne à mes pains." },
        dispo = { "Écris quand tu veux, je suis debout la nuit.", "La porte de derrière est toujours ouverte.", "Prends soin de toi." },
    },
    presente = {
        "Bonsoir, moi c'est Idris, je suis boulanger. La nuit, je vois tomber des pierres du ciel par la fenêtre du fournil, et le jour je dors. Si ça te dit d'aller les chercher, je te raconte où.",
    },
    echanges = {
        rire = { "Tu m'as fait rater une baguette.", "Je ris tout seul dans le fournil, merci.", "Elle est bien, celle-là. Je la raconterai au chat." },
        emu = { "C'est gentil. Je ne sais pas quoi répondre, alors merci.", "Merci. Vraiment.", "Ça me fait du bien que tu me le dises." },
        choc = { "Assieds-toi un moment. Respire.", "Je sais. Moi aussi, il m'a fallu un peu de temps.", "Mange un truc sucré, ça aide." },
        fier = { "Vas-y, vante-toi un peu.", "Je ne dis pas le contraire.", "Attention, trop de levure et ça déborde." },
    },
    tons = {
        fier = { "une vraie pro", "Record battu" },
        emu = { "Ça fait du bien", "J'avais besoin de ça", "Merci pour l'endroit", "C'était beau", "pensé à ma mère", "toute légère", "tout le chemin", "Tu m'as convertie" },
        choc = { "pas radioactif", "Elle me regarde", "c'est bizarre" },
        rire = { "Je crois que j'ai dormi", "Il comprend rien", "un moustique", "mon téléphone une fois", "mal aux genoux" },
    },
}
