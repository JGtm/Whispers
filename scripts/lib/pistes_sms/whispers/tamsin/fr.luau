-- Tamsin Rahimi, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Livraisons", role = "Livreuse à scooter",
        debuts = { "vite fait, j'ai un truc", "entre deux livraisons", "je t'écris du feu rouge", "ok ça c'est pour toi", "avant que j'oublie" },
        fins = { "j'ai pas le temps, vas-y toi", "tu me diras", "bon, je file, ça refroidit", "fais gaffe à toi", "voilà, à toi" },
        reactions = { "cool, je peux arrêter d'y penser", "ah bah nickel", "trop bien. moi j'ai eu 40 centimes de pourboire", "je savais que t'irais", "5 étoiles pour toi", "yes. je le note" },
    },
    voix = {
        tics = { "mon scooter fait un bruit bizarre", "le client dit que ses frites sont froides. il a commandé des sushis", "attends, on me klaxonne", "encore un code d'immeuble faux", "j'ai 11 minutes pour traverser la ville", "je mange dans l'ascenseur, juge pas" },
        encore = { "t'en as fait plein, sérieux", "à ce stade tu peux prendre mon poste.", "à ce rythme je vais devoir trouver d'autres toits", "tu vas plus vite que mon appli", "continue, j'en vois tous les jours", "franchement je pensais que tu laisserais tomber" },
        lot = { "grosse journée, je t'envoie tout", "j'en ai plusieurs, prends l'ordre que tu veux", "bon, j'ai vidé mes notes", "tout ça, c'est la tournée d'hier" },
        epuise = { "là j'ai plus rien, faut que je roule", "rien vu de neuf aujourd'hui", "j'ai fait que des bureaux cette semaine, y a rien", "à sec. je regarde ce soir" },
    },
    jason = {
        boites = { "Je l'ai, la boîte jaune.", "C'est bon, vidée.", "Trouvée. Ça se mérite, dis donc.", "Fait. Mes genoux te remercient pas.", "Je l'ai. Y avait pas grand-chose, mais je prends.", "Ouais, elle y était.", "Boîte ouverte. Suivante.", "Je l'ai eue. Bien vu, Tamsin." },
        colis = { "C'est récupéré.", "Je l'ai. J'ai rien touché d'autre.", "Trouvé, c'est dans le sac.", "J'ai pris ce qu'il y avait.", "C'est fait. Personne m'a vu.", "Je l'ai. Pile où tu disais.", "Ok, c'est pour moi, ça.", "Récupéré. Drôle d'endroit pour laisser ça." },
        rencontres = { "J'y suis allé. T'avais raison.", "Vu. Je sais pas quoi en penser.", "C'était bien là. Y a de tout dans cette ville.", "J'y étais. J'ai pas tout compris.", "Ouais, j'ai vu ça.", "Vu. Je suis resté deux minutes, ça suffit.", "C'est fait. Bizarre, ton coin.", "Trouvé. On a causé un peu." },
    },
    lucia = {
        boites = { "Je l'ai !! T'es la meilleure", "Ouverte. J'adore ces boîtes, j'ai l'impression que c'est mon anniversaire.", "C'est bon, je suis passée. J'ai cassé un ongle, tu me le paies.", "Je l'ai ! J'ai les mains toutes noires, mais je l'ai.", "Trouvée. Jason regardait, il servait à rien.", "Vidée. Merci ma belle.", "Eh, je l'ai eue du premier coup.", "Bon, j'ai failli tomber, mais je l'ai." },
        colis = { "Hop, dans mon sac.", "Je l'ai. C'est Noël ou quoi ?", "Récupéré ! Celui qui l'a laissé là va pleurer.", "C'est pris. Je dis merci à qui ?", "Je l'ai trouvé en deux secondes, avoue c'est fort.", "Ok, j'ai tout pris. Tout.", "Trouvé. J'ai les mains qui collent, je veux pas savoir.", "C'est à moi maintenant. J'ai même pas honte." },
        rencontres = { "J'y suis allée, j'ai adoré.", "Mais c'était quoi, ça ?", "Vu ! J'ai filmé, je te montrerai.", "Oh la la, Tamsin. Quel numéro.", "J'y suis restée une heure, c'est malin.", "Trouvé. Cette ville, je te jure.", "J'ai rigolé toute seule en repartant.", "C'est fait ! T'en as d'autres, des comme ça ?" },
    },
    au_revoir = {
        ecrira = { "je t'écris si je vois un truc", "bon, j'ai une commande. à plus", "je te redis après ma tournée" },
        dispo = { "écris si tu veux, je réponds aux feux", "je suis dehors jusqu'à minuit de toute façon", "allez, à plus" },
    },
    presente = {
        "salut, c'est Tamsin, je livre des repas en scooter. je vois des boîtes jaunes partout mais l'appli me suit au gps, si je m'arrête je perds la course. je t'envoie les adresses et tu gardes ce que tu trouves",
    },
    echanges = {
        rire = { "haha ok", "je suis morte, j'ai failli rater mon virage", "arrête, je conduis" },
        emu = { "oh. c'est gentil ça", "personne me dit jamais ça, d'habitude on me demande où est la sauce", "bon, ça fait plaisir" },
        choc = { "ah ouais quand même", "et encore, t'as pas vu mes clients", "bienvenue dans ma vie" },
        fier = { "la classe", "ok ok, je m'incline", "si j'avais de la monnaie je te filerais un pourboire" },
    },
    tons = {
        fier = { "du premier coup", "avoue c'est fort" },
        emu = { "T'es la meilleure", "j'ai adoré", "Merci ma belle", "Bien vu, Tamsin" },
        choc = { "pas quoi en penser", "c'était quoi, ça", "Bizarre, ton coin", "failli tomber" },
        rire = { "Mes genoux", "il servait à rien", "va pleurer", "rigolé toute seule", "tu me le paies" },
    },
}
