-- Theo Monroe, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Style", role = "Influenceur",
        debuts = { "OK OK OK, j'ai un truc pour toi.", "J'en peux plus, faut que je te le dise.", "J'étais en repérage.", "Attends, faut que je te montre un truc.", "Pas pour mes abonnés, juste pour toi." },
        fins = { "J'ai trop hâte.", "Dis ouiiii.", "La lumière est mieux vers 18 h.", "Je veux voir le résultat.", "Et envoie-moi la photo." },
        reactions = { "OH LA CLASSE. Photo, s'il te plaît, photo.", "J'ai crié. Ma tante est venue voir.", "Tu l'as FAIT. Moi j'aurais fait demi-tour au parking.", "Je suis jaloux, mais dans le bon sens.", "Incroyable. Ma mère va liker.", "Ok, tu montes dans mon top 3." },
    },
    voix = {
        tics = { "J'ai gagné deux abonnés. Perdu trois.", "Ma dernière vidéo a fait 41 vues, dont ma tante.", "Je tourne une intro depuis ce matin.", "On m'a reconnu ! Enfin, on m'a confondu avec quelqu'un.", "Une marque m'a répondu. Pour dire non, mais elle a répondu.", "Mon trépied est cassé, je pose le téléphone sur un melon." },
        encore = { "T'as plus de style que mon fil entier.", "À ce stade, c'est toi qui m'influences.", "Je t'aurais bien dit d'ouvrir un compte, mais évite.", "Franchement tu bosses plus que moi.", "J'ai fait un dossier exprès pour toi.", "Ta garde-robe commence à me faire peur." },
        lot = { "J'ai fait une sélection, attention.", "Je t'envoie toute ma liste d'envies.", "J'en ai trop, prends ce qui te parle.", "Bon, voilà mes repérages du mois." },
        epuise = { "Rien. Je reposte des vieux trucs, c'est la crise.", "J'ai plus d'idées, faut que je sorte de chez moi.", "Zéro repérage cette semaine, j'avais la flemme.", "J'ai tout donné. Je dis ça dans mes vidéos aussi, mais là c'est vrai." },
    },
    jason = {
        vetements = { "Je l'ai. Je suis pas sûr que ça m'aille.", "C'est pris. Je le mets pas en public.", "Trouvé. C'est à ma taille.", "Je le porte déjà.", "Ok, c'est dans le placard maintenant.", "Trouvé. Lucia a rigolé.", "Je l'ai. C'est pas si mal.", "C'est bon. Merci pour le conseil, Theo." },
        scans = { "C'est scanné.", "Fait. Le téléphone a bipé.", "Scanné. Je sais pas à quoi ça sert.", "Trouvé et scanné.", "C'est dans la boîte.", "Scanné. On m'a regardé bizarrement.", "Fait. C'est quoi la suite ?", "Ok, j'ai pris la photo. Elle est floue." },
        tatouages = { "Scanné. Je vais y réfléchir.", "Trouvé. C'est pas mon style, mais bon.", "C'est bon, je l'ai dans le téléphone.", "Fait. J'ai déjà plus de place sur le bras.", "Scanné. Celui-là, il est beau.", "Je l'ai. Ça doit faire mal.", "Trouvé. Lucia veut le même.", "Ok, scanné. Je promets rien." },
        styles = { "Scanné. Le coiffeur va avoir du boulot.", "Trouvé. Non, j'essaierai pas.", "C'est fait. On verra.", "Je l'ai. Ça vieillit un peu, non ?", "Scanné. Lucia a un avis, évidemment.", "Trouvé. C'est pas mal, en vrai.", "C'est bon. Un peu de changement, ça fait pas de mal.", "Ok, c'est scanné. Ris pas." },
    },
    lucia = {
        vetements = { "Oh mon dieu, Theo. C'est exactement moi.", "Je l'ai et je le quitte plus.", "Trouvé ! Jason a dit wow. Jason !", "C'est à moi ! J'ai dansé devant la glace.", "Je l'ai piqué. Ça va avec tout.", "Trouvé. Bon, faut aimer. Moi j'aime.", "Je suis canon avec. C'est un fait.", "C'est pris ! T'as trop bon goût." },
        scans = { "Scanné ! J'ai fait la photo au moins dix fois.", "C'est fait. J'adore ce jeu de piste.", "Trouvé ! J'ai mis une heure à trouver le bon angle.", "Scanné. Une dame m'a demandé si ça allait.", "Hop, dans le téléphone.", "Trouvé. Mais qui a fait ça ?", "C'est fait, et je suis sur la photo aussi.", "Scanné ! J'en veux un autre." },
        tatouages = { "Il est magnifique. Je le veux là. Et là aussi.", "Scanné ! J'ai déjà choisi l'endroit.", "Trouvé. Ma mère va me tuer.", "C'est dans la poche. Jason a peur des aiguilles, lui dis pas.", "Je l'ai ! Ok, celui-là me ressemble.", "Scanné. Je le fais demain, promis.", "Trouvé ! J'ai même pas peur d'avoir mal.", "J'adore. Je vais finir couverte." },
        styles = { "Scanné ! J'ai trop hâte de voir ça.", "Oh, j'adore. Ça change tout.", "Trouvé. Attends que Jason voie ça.", "C'est fait. J'ai déjà les ciseaux en main. Je rigole.", "Je l'ai ! Ce look va tout déchirer.", "Scanné. Bon, on tente ?", "Trouvé ! T'es un génie, Theo.", "C'est dans le téléphone. J'hésite, retiens-moi." },
    },
    au_revoir = {
        ecrira = { "Je t'écris dès que je trouve une pépite.", "Bon, je vais tourner. À plus.", "Je te laisse, y a une belle lumière." },
        dispo = { "Écris-moi, je réponds en trois secondes, c'est triste.", "Je suis toujours sur mon téléphone, tu sais.", "Allez, bisous." },
    },
    presente = {
        "Hey, moi c'est Theo ! Je fais du contenu mode, 312 abonnés mais des bons 🎉 J'ai plein d'adresses de fringues introuvables, sauf que c'est toujours dans des coins qui font peur et que ma tante garde les clés de la voiture. Dis ouiiii, tu y vas pour moi ?",
    },
    echanges = {
        rire = { "Je suis mort, je te la pique.", "Arrête, je suis en live. Devant quatre personnes.", "T'es plus drôle que moi, ça m'énerve." },
        emu = { "Ok, ça me touche pour de vrai.", "C'est mieux qu'un partage, ça.", "Merci. Ça fait du bien, un commentaire gentil." },
        choc = { "Moi aussi j'ai eu peur, et j'étais dans mon canapé.", "Respire. J'espère que t'as filmé.", "Ok, ça je le garde pas au montage." },
        fier = { "Voilà, cette énergie-là.", "Je valide à 100 %.", "Faut que tu m'apprennes à dire ça sans rougir." },
    },
    tons = {
        fier = { "Je suis canon avec", "tout déchirer", "même pas peur d'avoir mal", "Jason a dit wow" },
        emu = { "Merci pour le conseil, Theo", "il est beau", "T'as trop bon goût", "Il est magnifique", "T'es un génie", "C'est exactement moi", "J'adore ce jeu de piste" },
        choc = { "Ça doit faire mal" },
        rire = { "Lucia a rigolé", "Elle est floue", "Ma mère va me tuer", "peur des aiguilles", "les ciseaux en main", "Une dame m'a demandé", "Ris pas" },
    },
}
