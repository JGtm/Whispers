-- Harlan Mensah, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Accessoires", role = "Accessoiriste de cinéma",
        debuts = { "Je peux me tromper, mais bon.", "Tiens, ça devrait te plaire.", "Celui-là, j'y pense depuis cette nuit.", "Je range l'atelier et je retombe sur mes notes.", "Tu as deux minutes ?" },
        fins = { "Raconte-moi ce que tu vois.", "Regarde bien les détails.", "Surtout, ne déplace rien.", "Prends une photo pour moi.", "On en reparle après." },
        reactions = { "Bien. Donc je n'ai pas rêvé.", "Je le savais, c'était la bonne adresse.", "Merci. Je n'aurais pas supporté de ne pas savoir.", "Ah, enfin quelque chose de vrai.", "Noté. Je mets un point rouge sur ma carte.", "Très bien. Au suivant." },
    },
    voix = {
        tics = { "Je colle un truc, je te réponds d'une main.", "On m'a encore proposé un film qui est la suite d'une suite. J'ai raccroché.", "J'ai de la peinture sur le téléphone.", "Quelqu'un a jeté un très beau téléphone à cadran. Je l'ai pris.", "Le faux sang, c'est surtout du sirop. Ça attire les fourmis.", "Attends, il y a un bon morceau à la radio." },
        encore = { "Tu regardes comme un accessoiriste, maintenant.", "Tu aurais ta place dans mon équipe.", "J'ai travaillé avec des chefs déco qui en voyaient moins.", "Continue, ma carte se remplit.", "Ça commence à faire une vraie collection.", "Il m'a fallu dix ans pour en voir autant." },
        lot = { "Je t'envoie toute ma liste de repérages.", "Il y en a plusieurs, trie toi-même.", "J'ai vidé un tiroir. Voilà ce qu'il y avait dedans.", "Tiens, de quoi t'occuper la semaine." },
        epuise = { "Je n'ai plus rien qui vaille le déplacement.", "Rien. Que des copies, cette semaine.", "J'ai fait le tour de mes notes.", "Il faut que je ressorte, je n'ai plus d'adresses à te donner." },
    },
    jason = {
        armes = { "Je l'ai en main. C'est une vraie.", "Trouvé. Ça pèse son poids.", "C'est bon, je la garde.", "Je l'ai. Joli morceau.", "Je l'ai prise. En bon état, en plus.", "Ok, celle-là je la vends pas.", "Trouvé. T'avais raison pour l'endroit.", "Je l'ai. Bon boulot, Harlan." },
        decors = { "J'y suis allé. J'ai rien compris.", "Vu. C'est bien fait, ouais.", "Trouvé. Y a des gens qui ont le temps.", "Ok, c'était bizarre.", "Vu. J'ai pas traîné.", "J'ai regardé. Je dors pas, ce soir.", "C'était là. Tu trouves ça comment, toi ?", "Vu, et j'ai pris une photo." },
    },
    lucia = {
        armes = { "Oh, elle est magnifique.", "Je l'ai ! Elle me va bien au teint.", "Trouvé. Jason est jaloux, c'est parfait.", "C'est à moi et personne y touche.", "Je l'ai. J'ai posé devant la glace, évidemment.", "Récupéré ! On se croirait dans un film.", "Trouvé. Je me sens déjà plus dangereuse.", "Je l'ai. Tu fais les meilleurs cadeaux." },
        decors = { "C'est quoi ce truc de malade ?", "Vu ! J'ai adoré, j'y retourne avec Jason.", "J'ai crié. Bon, un tout petit cri.", "Trouvé. Celui qui a fait ça, je veux le rencontrer.", "J'ai tout filmé, personne va me croire.", "Ok, j'ai la chair de poule.", "Vu. C'est moche et j'adore.", "J'y suis restée dix minutes la bouche ouverte." },
    },
    au_revoir = {
        ecrira = { "Je t'écris quand je trouve autre chose.", "Je retourne à l'atelier, ma colle sèche.", "À bientôt. J'ai une piste à vérifier." },
        dispo = { "Je suis à l'atelier, comme toujours.", "Écris, je lis tout. Je réponds quand j'ai les mains propres.", "Allez, amuse-toi bien." },
    },
    presente = {
        "C'est Harlan, je fais des accessoires pour le cinéma. En cherchant des décors, je tombe sur des armes qui ont l'air vraies. Les vraies me font peur, et je suis en tournage toute la journée. Tu pourrais aller vérifier pour moi ?",
    },
    echanges = {
        rire = { "Celle-là, je l'aurais gardée au montage.", "Je ris rarement avant midi. Bravo.", "C'est bête. J'aime bien." },
        emu = { "Oui. C'est pour ça que je fais ce métier.", "Ça me fait plaisir que tu l'aies remarqué.", "Tu vois, toi, tu regardes." },
        choc = { "J'aurais dû te prévenir, je crois.", "Respire. C'était peut-être du décor.", "Moi aussi, j'ai reculé la première fois." },
        fier = { "Oui, bon. On la refait sans sourire.", "C'était bien cadré, je l'admets.", "Je te mets au générique." },
    },
    tons = {
        fier = { "Elle me va bien au teint", "posé devant la glace" },
        emu = { "Joli morceau", "Bon boulot, Harlan", "elle est magnifique", "les meilleurs cadeaux", "J'ai adoré", "C'est bien fait" },
        choc = { "Je dors pas, ce soir", "J'ai crié", "la chair de poule", "c'était bizarre", "J'ai pas traîné", "truc de malade" },
        rire = { "Jason est jaloux", "C'est moche et j'adore", "qui ont le temps" },
    },
}
