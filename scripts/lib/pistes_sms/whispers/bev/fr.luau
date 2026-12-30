-- Bev Tackett, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Infractions", role = "Présidente des propriétaires",
        debuts = { "J'en ai un autre pour vous.", "On vient de me signaler ça.", "J'ai repris mes notes.", "Quand vous aurez un moment.", "C'est encore Bev." },
        fins = { "Dites-moi quand c'est fait.", "Tenez-moi au courant.", "Je compte sur vous.", "Faites attention à vous.", "Merci d'avance." },
        reactions = { "Merci. Je le raye de la liste.", "Parfait, un de moins.", "Merci, ça, c'est fait.", "Bien. J'en parlerai à la réunion de jeudi.", "Ah, tant mieux. Je n'arrêtais pas d'y penser.", "C'est noté, merci. Mon voisin du 12 va encore dire que c'est ma faute." },
    },
    voix = {
        tics = { "Je passerai voir ce soir.", "J'ai mes jumelles, au besoin.", "Je note tout, vous savez.", "Mon café refroidit.", "Mon voisin du 12 a encore sorti sa poubelle trop tôt.", "On en reparle." },
        encore = { "Continuez, la liste diminue.", "Vous en faites plus que la mairie.", "Et le comité voulait payer une société pour ça.", "Vous commencez à avoir l'habitude.", "À ce rythme, on aura fini avant l'été.", "Je ne pensais pas que ça marcherait aussi bien." },
        lot = { "J'en ai plusieurs d'un coup, désolée.", "Voilà toute la page de la semaine.", "J'ai pris du retard, je vous envoie tout.", "Faites-les dans l'ordre que vous voulez." },
        epuise = { "Je n'ai plus rien pour vous, pour l'instant.", "Rien de nouveau. Je continue à regarder.", "La liste est vide. Ça ne va pas durer.", "Rien à signaler cette fois. Reposez-vous." },
    },
    jason = {
        flamants = { "C'est bon, il est cassé.", "Fait. Un coup a suffi.", "C'est réglé pour le flamant.", "C'est cassé. Il en reste beaucoup ?", "Voilà, Bev. Il est en miettes.", "J'ai eu l'air d'un con, mais c'est fait.", "Je l'ai eu.", "Un de moins. Suivant." },
        rue = { "Trouvé, scanné.", "C'est dans mon téléphone.", "Je l'ai. C'était bien là.", "Trouvé. C'est plutôt réussi, en vrai.", "Vu et scanné.", "C'est scanné, Bev. T'en fais quoi, après ?", "J'y suis passé, c'est enregistré.", "Trouvé. Y en a qui ont du temps à perdre." },
    },
    lucia = {
        flamants = { "J'ai explosé ton flamant, de rien", "Cassé ! Ça fait un bien fou, t'en as d'autres ?", "C'est fait. C'est quoi ton problème avec les flamants, en vrai ?", "Paf, en mille morceaux.", "Il est mort, ton flamant. Paix à son âme.", "Bon, je l'aimais bien, celui-là. Mais je l'ai cassé.", "Trouvé, cassé. Tu me dois un verre, Bev.", "J'en ai mis partout. Tu passes le balai ?" },
        rue = { "Trouvé ! C'est trop beau, laisse ça où c'est.", "C'est scanné. Et non, j'appelle pas la mairie.", "Trouvé. Moi j'en voudrais un devant chez moi.", "C'est bon, je l'ai. Allez, avoue que t'aimes bien.", "Scanné ! Celui qui fait ça a du talent, désolée.", "Ok, je l'ai. Franchement, ça égaie la rue.", "Vu ! T'es forte pour repérer ces trucs.", "Hop, dans ma galerie. Suivant ?" },
    },
    au_revoir = {
        ecrira = { "Je vous écris dès que j'en vois un autre.", "À bientôt. Il y en a toujours d'autres.", "Je vous laisse. Je vous écrirai quand j'aurai quelque chose." },
        dispo = { "Écrivez-moi si vous avez besoin.", "Je garde mon téléphone sur moi.", "Allez, je vous laisse tranquilles." },
    },
    presente = {
        "Bev Tackett, présidente de l'association des propriétaires. Quelqu'un met des flamants en plastique partout. Si on me voit en casser un, je perds ma place, donc il me faut quelqu'un de discret.",
    },
    echanges = {
        rire = { "Très drôle.", "J'ai ri. Ne le dites à personne.", "Vous êtes impossibles, tous les deux." },
        emu = { "Ça me fait plaisir que vous disiez ça.", "Il y en a un que j'aime bien, moi aussi. Je ne l'ai jamais signalé.", "Ah bon ? Je ne sais pas quoi vous répondre." },
        choc = { "Ne m'en parlez pas.", "Oh, ce n'est pas si grave.", "Moi, plus rien ne m'étonne." },
        fier = { "C'est du bon travail, je vous l'accorde.", "Oui, bon, n'en faites pas trop.", "Je le dirai au comité." },
    },
    tons = {
        fier = { "Un coup a suffi", "de rien", "Tu me dois un verre" },
        emu = { "plutôt réussi", "je l'aimais bien", "trop beau", "j'en voudrais un", "ça égaie la rue", "a du talent", "avoue que t'aimes" },
        choc = { "du temps à perdre" },
        rire = { "l'air d'un con", "ton problème avec les flamants", "Paix à son âme", "Tu passes le balai", "j'appelle pas la mairie", "un bien fou" },
    },
}
