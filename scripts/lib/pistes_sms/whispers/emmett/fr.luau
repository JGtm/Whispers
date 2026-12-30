-- Emmett Frost, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Sinistres", role = "Expert en assurances",
        debuts = { "Bonjour. J'ai un dossier.", "Je sors d'une visite.", "Ceci n'est pas un conseil.", "J'ai relu un contrat ce matin.", "Vous ai-je parlé de celui-ci ?" },
        fins = { "Je ne vous ai rien dit.", "Je ne serai pas dans le quartier.", "Mettez des gants, il fait frais.", "À votre place, je lirais ce message deux fois.", "Bien à vous." },
        reactions = { "Bien. Je vais recevoir un appel, alors.", "Je m'en doutais un peu.", "Le client va être très surpris.", "Merci. Je prépare le formulaire.", "Très bien. Je n'ai rien lu.", "C'est la vie. Il y aura une franchise." },
    },
    voix = {
        tics = { "Je bois un café en terrasse, il fait très beau.", "Mon stylo fuit, excusez-moi.", "Un client m'a déclaré trois fois le même piano.", "Je suis en rendez-vous toute la matinée.", "Au fait, relisez votre assurance habitation.", "Les gens gardent leurs codes sur des papiers. Tous." },
        encore = { "J'ai rarement eu autant de travail.", "Le siège se demande ce qui se passe en Leonida.", "Mes statistiques vont être intéressantes, cette année.", "Vous tenez le rythme, c'est appréciable.", "On va finir par me demander des explications.", "J'ai dû racheter des classeurs." },
        lot = { "Plusieurs dossiers sont arrivés en même temps.", "Je vous transmets toute la pile.", "Voici mes visites de la semaine.", "Prenez votre temps, il y en a quelques-uns." },
        epuise = { "Je n'ai plus de dossier ouvert.", "Tout le monde a l'air bien protégé, en ce moment.", "Rien cette semaine. Je prends mon vendredi.", "Mon bureau est vide. C'est assez agréable." },
    },
    jason = {
        coffres = { "Le coffre est vide.", "C'est ouvert. Ça a pris deux minutes.", "Fait. Tes infos étaient bonnes.", "J'ai l'argent.", "C'est bon. J'ai refermé derrière moi.", "Réglé. Ton client est pas malin.", "J'y suis passé. Il reste plus rien.", "Ouvert. J'ai gardé la monnaie." },
        conteneurs = { "Il est ouvert, le conteneur.", "C'est fait. Ça fait un boucan, ces trucs.", "Vidé. Y avait de quoi faire.", "Je l'ai ouvert. Bon tuyau.", "Trouvé. J'ai dû pousser deux trois trucs.", "C'est bon, j'ai tout chargé.", "Ouvert. J'ai mal au dos, maintenant.", "Fait. Personne a rien demandé." },
    },
    lucia = {
        coffres = { "Coffre ouvert ! J'ai des doigts de fée.", "C'est vidé, Emmett. Envoie ton formulaire.", "Fait. J'ai laissé un petit mot, c'est plus poli.", "Oh la la, tout cet argent tout seul dans le noir.", "C'est bon ! J'ai fait ça en talons.", "Ouvert. Ils méritaient pas ce coffre.", "J'ai tout pris. Ils sont assurés, non ?", "Et voilà. Tu peux être fier de moi." },
        conteneurs = { "Ouvert ! On dirait une pochette-surprise, en énorme.", "J'ai fait des étincelles partout, c'était trop beau.", "Vidé. Jason porte, moi je supervise.", "C'est fait. J'en ai plein les cheveux.", "Conteneur ouvert, et j'ai mis une musique de film.", "J'ai tout pris, même le truc que je sais pas ce que c'est.", "Trouvé ! Je me suis perdue trois fois, mais trouvé.", "Fait. La prochaine fois, préviens-moi pour la poussière." },
    },
    au_revoir = {
        ecrira = { "Je vous écrirai après ma prochaine visite.", "Je dois vous laisser, un client m'attend.", "À bientôt. Il y a toujours un prochain dossier." },
        dispo = { "Vous avez mon numéro.", "Je réponds aux heures de bureau, et souvent après.", "Bonne route à vous deux." },
    },
    presente = {
        "Emmett Frost, assurances. Je visite des commerces et je note ce qui est mal fermé. Si je touche à quoi que ce soit, je perds mon agrément. Vous, non.",
    },
    echanges = {
        rire = { "Je ris, mais en silence. Je suis en réunion.", "Très bon. Je ne peux pas le mettre dans le rapport.", "Vous me changez de mes clients." },
        emu = { "C'est aimable. On ne remercie pas souvent un expert.", "Merci. J'en parlerai à ma femme, sans les détails.", "Ça me touche, vraiment." },
        choc = { "J'ai vu pire. Un jacuzzi, au cinquième étage.", "Oui, les gens sont étonnants.", "Respirez. Personne n'est blessé, c'est le principal." },
        fier = { "C'est du travail soigné, je le reconnais.", "Je n'aurais pas fait mieux. Je n'aurais rien fait, d'ailleurs.", "Vous devriez voir les autres dossiers." },
    },
    tons = {
        fier = { "doigts de fée", "en talons", "fier de moi", "Ça a pris deux minutes" },
        emu = { "Bon tuyau", "c'était trop beau", "un petit mot" },
        choc = { "Ça fait un boucan", "Je me suis perdue" },
        rire = { "gardé la monnaie", "Ils sont assurés, non", "moi je supervise", "plein les cheveux", "mal au dos", "pas malin", "musique de film", "que je sais pas ce que c'est" },
    },
}
