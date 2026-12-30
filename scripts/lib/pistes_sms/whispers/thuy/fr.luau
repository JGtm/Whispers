-- Thuy Landry, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Marais et mer", role = "Guide dans les marais",
        debuts = { "Alors, assieds-toi, c'est une bonne.", "Champion vient de me le rappeler.", "J'étais au ponton avec ma cousine.", "Bon, je te le dis vite, j'ai des clients.", "Tu as pris ton petit déjeuner ?" },
        fins = { "Et mets de la crème solaire.", "Champion te dit bonjour.", "Prends de l'eau avec toi.", "Tu me diras si ça a changé.", "Reviens avant la nuit, hein." },
        reactions = { "Ah, je le savais ! Champion aussi.", "Bravo. Je vais le raconter en doublant les chiffres.", "Eh ben voilà ! C'était pas plus dur que ça.", "Je suis contente. Vraiment, hein.", "Ha ! Les clients de mardi l'ont cherché trois heures.", "Formidable. Je mets une croix sur la carte." },
    },
    voix = {
        tics = { "Champion a mangé un sandwich entier, avec le papier.", "J'ai un touriste qui veut caresser un alligator. Je lui explique.", "Il y a un moustique dans la cuisine, je te laisse deux minutes.", "Ma cousine m'appelle. Je décroche pas.", "J'ai perdu une botte dans la vase ce matin.", "Champion ronfle si fort que je m'entends pas écrire." },
        encore = { "Tu vas finir par me prendre mon boulot.", "Tu fais partie de la famille, Champion l'a décidé.", "J'ai des clients qui viennent depuis dix ans et qui en ont vu moins.", "Continue comme ça et je t'offre une casquette.", "Tu connais le coin mieux que moi, maintenant.", "On va manquer de place sur ma carte." },
        lot = { "J'en ai plein, choisis.", "Je t'envoie tout, sinon j'oublie.", "Prépare une glacière, il y en a pour la semaine.", "Bon, ça m'est revenu d'un coup, tiens." },
        epuise = { "Plus rien, là. Faut laisser la nature souffler.", "J'ai fait le tour, même Champion cherche.", "Rien de neuf. L'eau est trop haute.", "Je suis à sec. Je vais demander autour de moi, au ponton." },
    },
    jason = {
        chasse = { "J'y suis allé. J'ai attendu, c'était bien.", "Je suis passé au coin que t'as dit.", "J'y étais. Y avait du mouvement.", "Vu. J'ai fait doucement, comme t'as dit.", "J'y suis allé. J'ai de la boue jusque-là.", "Bon coin, Thuy. J'y retournerai.", "J'ai fait le tour. Rien m'a mordu.", "Ok, j'y suis passé. C'est calme, là-bas." },
        peche = { "J'y suis allé. C'est un bon coin.", "J'ai lancé deux trois fois. Ça mord.", "J'y étais. J'ai pensé à rien, c'était bien.", "Trouvé le coin. Merci, Thuy.", "J'ai pêché un peu. Je dirai pas la taille.", "J'y suis passé. Y avait personne.", "Bon endroit. J'ai perdu un leurre.", "Ok, j'y suis allé. Je pue le poisson." },
        doublons = { "J'ai le doublon.", "Trouvé. Ça a sonné tout de suite.", "Je l'ai. J'ai de l'eau dans les oreilles.", "Une pièce d'or, ouais. Pas mal.", "Je l'ai. J'ai creusé partout avant.", "C'est bon, il est dans ma poche.", "Trouvé. Ça rapporte, ton truc.", "Je l'ai eu. J'ai failli manquer d'air." },
        bouteilles = { "J'ai la bouteille.", "Trouvée. J'ai lu le mot.", "Je l'ai. L'écriture est dégueulasse.", "C'est bon, bouteille ouverte.", "Trouvée. Drôle de message.", "Je l'ai. Ça m'a fait réfléchir.", "J'ai trouvé. Y a vraiment un papier dedans.", "Ok, je l'ai lue." },
        tresors = { "J'ai remonté le truc.", "Trouvé, sous le sable.", "Je l'ai. C'est du vrai ?", "C'est bon, je suis ressorti avec.", "Je l'ai. Ça a passé du temps là-dessous.", "Trouvé. J'ai cru que c'était une canette.", "Je l'ai. Merci pour le coin.", "Ok, c'est dans le sac. Je suis trempé." },
    },
    lucia = {
        chasse = { "J'y suis allée ! J'ai marché dans un truc, je veux pas savoir.", "J'y étais. J'ai chuchoté pendant une heure.", "Trop beau, ce coin. J'ai presque rien dit.", "J'ai fait le tour. Dis à Champion que j'ai pas eu peur.", "J'y suis allée. Jason a crié avant moi.", "C'est fait ! J'ai une feuille dans les cheveux.", "J'ai vu l'endroit. La nature, c'est dingue.", "J'y étais ! Les moustiques m'ont adorée." },
        peche = { "J'y suis allée. La pêche, c'est long, dis donc.", "J'ai lancé la ligne ! Derrière moi, mais je l'ai lancée.", "Trouvé le coin. J'ai bronzé, surtout.", "J'y étais ! J'ai parlé aux poissons, ils s'en fichent.", "C'est magnifique, là-bas. Merci, Thuy.", "J'y suis allée avec Jason. Il a pas dit un mot, il était heureux.", "J'ai trouvé l'endroit. Mes ongles sont foutus.", "Ok, j'ai compris pourquoi t'aimes ça." },
        doublons = { "Un doublon ! Je suis une pirate !", "Je l'ai ! J'ai mordu dedans, comme dans les films.", "Trouvé. J'ai des algues plein les cheveux, mais je suis riche.", "J'ai la pièce ! J'en veux dix autres.", "Il brille ! Jason veut le tenir, non.", "Trouvé ! Le détecteur m'a cassé les oreilles.", "Je l'ai eu, et j'ai vu une tortue en plus.", "Une pièce d'or pour moi. Merci, l'océan." },
        bouteilles = { "J'ai la bouteille ! J'adore, on dirait un film.", "Je l'ai lue. J'ai eu un frisson.", "Trouvée ! J'ai cru que c'était une lettre d'amour.", "J'ai lu le message à Jason avec la voix et tout.", "Je l'ai. Qui fait encore ça, sérieux ?", "Trouvée. J'ai envie d'en écrire une, maintenant.", "La bouteille est à moi. Et l'histoire aussi.", "Trouvée ! C'est un peu triste, non ?" },
        tresors = { "J'ai trouvé un trésor. Un vrai trésor, Thuy !", "Je l'ai ! Je veux pas le vendre, c'est trop beau.", "Remonté ! J'ai crié sous l'eau, ça marche pas.", "C'est à moi, le musée peut pleurer.", "Trouvé. Je suis trempée, mais c'est moi la reine des mers.", "Je l'ai ! Des siècles là-dessous, et paf, moi.", "Trouvé ! J'ai un crabe dans la botte.", "Je l'ai. Jason l'a fait tomber deux fois." },
    },
    au_revoir = {
        ecrira = { "Je t'écris dès que je sors en bateau.", "Bon, les clients arrivent. À plus tard.", "Je file, Champion est tombé à l'eau." },
        dispo = { "Tu m'écris quand tu veux, j'ai du réseau au bout du ponton.", "Passe nous voir, il y a toujours du café.", "Allez, bonne route." },
    },
    presente = {
        "Salut ! Thuy Landry, guide dans les marais, et Champion c'est le chien. J'ai des touristes sur le bateau toute la journée, alors je vois passer des bêtes et des trésors sans pouvoir m'arrêter. Je te dis où et tu me racontes, bienvenue dans l'équipe !",
    },
    echanges = {
        rire = { "Ha ! Je la ressors au prochain groupe.", "Arrête, je vais tomber du bateau.", "Champion a remué la queue, il a compris." },
        emu = { "Oh, c'est gentil, ça. Je le répète à Champion.", "Tu vas me faire pleurer devant les clients.", "C'est pour ça que je fais ce métier, tu sais." },
        choc = { "Ça arrive. Bois un coup d'eau.", "Moi, la première fois, j'ai grimpé sur le toit du bateau.", "Respire, va. Champion aussi a peur de tout." },
        fier = { "Voyez-vous ça ! Bravo quand même.", "Je dirai à tout le monde que c'est moi qui t'ai appris.", "Allez, profite, tu l'as mérité." },
    },
    tons = {
        fier = { "Je suis une pirate", "j'ai pas eu peur", "le musée peut pleurer" },
        emu = { "Bon coin, Thuy", "c'était bien", "Trop beau, ce coin", "C'est magnifique, là-bas", "pourquoi t'aimes ça", "Un vrai trésor, Thuy", "c'est trop beau", "Merci pour le coin", "vu une tortue", "C'est un peu triste" },
        choc = { "failli manquer d'air", "eu un frisson" },
        rire = { "Je dirai pas la taille", "Derrière moi", "Je pue le poisson", "Jason a crié avant moi", "un crabe dans la botte", "ils s'en fichent", "une canette", "la reine des mers", "avec la voix et tout" },
    },
}
