-- Dana Quiroga, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Cascades", role = "Cascadeuse",
        debuts = { "J'ai pensé à toi, ça va te faire peur.", "Bon, écoute.", "J'ai ressorti mes carnets de tournage.", "Tiens, ça m'est revenu cette nuit.", "Accroche-toi." },
        fins = { "Et sans fermer les yeux, hein.", "Prends ton temps.", "Fais-le pour moi.", "Et vérifie ton matériel.", "Appelle-moi si tu te casses un truc." },
        reactions = { "Voilà. C'est tout ce que je demandais.", "Ah, ça fait du bien à entendre.", "Je te mets 8 sur 10. Oui, je suis dure.", "Bien joué. J'espère que tu n'as rien de cassé.", "J'aurais voulu voir ça.", "Parfait. Je le coche." },
    },
    voix = {
        tics = { "J'ai encore rêvé que je sautais d'un toit. Je me suis réveillée vexée.", "On m'a proposé de doubler une actrice qui descend un escalier. Un escalier.", "L'assurance a encore dit non.", "Je m'ennuie, tu n'imagines pas.", "Je suis en train de réparer un casque.", "J'ai fait onze films, et on ne voit mon visage dans aucun." },
        encore = { "Tu progresses, ça se voit.", "Sur un plateau, tu aurais déjà un contrat.", "Continue, j'ai l'impression d'y être.", "Tu commences à avoir une belle liste.", "Fais une pause si tu as mal quelque part, mais pas trop longue.", "Je vais finir par t'embaucher." },
        lot = { "J'en ai plusieurs, garde des forces.", "Tiens, tout mon carnet de la semaine.", "Enchaîne-les comme des prises, mais pas toutes ce soir.", "Je t'envoie tout, je n'arrive pas à choisir." },
        epuise = { "Je n'ai plus rien en réserve.", "Rien de neuf. Ménage ton dos.", "Il faut que je rappelle les copains du métier.", "Plus rien pour l'instant, et ça m'embête autant que toi." },
    },
    jason = {
        sauts = { "C'est fait. J'ai atterri sur les roues.", "Fait. La bagnole est morte, moi ça va.", "Saut réussi.", "Ouais, ça passe. De peu.", "C'est bon, je l'ai eu au troisième essai.", "Fait. J'ai fermé les yeux, je crois.", "J'ai sauté. Mets-moi une note.", "Ok, celui-là était bon." },
        parachutes = { "J'ai le parachute.", "Récupéré. Je redescends tranquille.", "Je l'ai. Bon, j'aime pas trop le vide.", "C'est bon, je l'ai sur le dos.", "Trouvé. J'ai sauté, tout va bien.", "Je l'ai pris. Belle vue.", "Ok, il y était.", "Je l'ai. Il s'est ouvert, c'est l'essentiel." },
        vehicules = { "C'est bon, je suis parti avec.", "Trouvé. Ça avance bien.", "Je l'ai. Ça a de la gueule, c'est vrai.", "C'est bon, c'est à moi.", "Trouvé. Personne a rien vu.", "J'ai fait un tour avec. Merci, Dana.", "Je l'ai. J'ai rien rayé, promis.", "Ouais, je comprends pourquoi tu m'en as parlé." },
    },
    lucia = {
        sauts = { "J'ai volé !! Pour de vrai !", "C'est fait. J'ai crié tout du long.", "Saut réussi, et j'ai même pas freiné.", "J'ai perdu une portière mais j'ai atterri.", "Encore ! J'en veux un autre.", "Fait. J'ai mis la musique à fond, t'aurais adoré.", "Du premier coup, Dana. Du premier coup.", "J'ai cru que j'allais mourir. Je recommence demain." },
        parachutes = { "J'ai le parachute, je saute, salut !", "Trouvé ! J'ai cru que j'y arriverais jamais.", "Je l'ai. C'est magnifique, là-haut.", "C'est bon ! J'ai atterri dans une piscine, ne demande pas.", "Hop, récupéré. J'ai même pas le vertige.", "Je l'ai. J'ai perdu une chaussure en route.", "J'ai sauté. J'ai pleuré, un peu. C'était beau.", "Trouvé, et je le garde dans la voiture." },
        vehicules = { "Je l'ai, c'est sublime.", "Trouvé ! Je t'emmène faire un tour quand tu veux.", "C'est moi qui conduis, Jason boude.", "C'est pris. Ça me va super bien.", "Trouvé. J'ai mis mes affaires dedans, donc c'est à moi.", "Oh, je suis amoureuse.", "C'est bon ! Tout le monde m'a regardée passer.", "Je l'ai. Et je rends rien." },
    },
    au_revoir = {
        ecrira = { "Je t'écris dès que je repère autre chose.", "Bon, l'assurance rappelle. Je vais encore être polie.", "Je continue à chercher. À plus." },
        dispo = { "Écris-moi quand tu veux, je m'ennuie.", "Je suis là. Je n'ai rien d'autre à faire.", "Allez, roule bien." },
    },
    presente = {
        "Salut, moi c'est Dana ! Vingt ans de cascades, et maintenant mon assurance m'interdit de sauter d'un trottoir. J'ai une liste de sauts longue comme le bras, il me faut quelqu'un d'un peu inconscient 😄",
    },
    echanges = {
        rire = { "Tu me fais mal aux côtes, arrête.", "Ha ! Je la garde, celle-là.", "J'aurais bien aimé travailler avec toi." },
        emu = { "Merci. Ça me manque, tu sais.", "Arrête, je vais finir par t'aimer bien.", "Je suis contente de t'avoir trouvé ce coin." },
        choc = { "C'est normal d'avoir peur. Moi aussi, j'avais peur.", "Ça passe au bout de dix minutes.", "La première fois, j'ai vomi dans mon casque." },
        fier = { "Il y a de quoi. C'était propre.", "Ne prends pas la grosse tête, le casque ne rentrera plus.", "Là, je suis jalouse." },
    },
    tons = {
        fier = { "même pas freiné", "Du premier coup, Dana", "Mets-moi une note", "même pas le vertige", "Ça me va super bien" },
        emu = { "Belle vue", "magnifique, là-haut", "C'était beau", "Ça a de la gueule", "je suis amoureuse", "t'aurais adoré", "c'est sublime" },
        choc = { "fermé les yeux", "allais mourir", "De peu", "j'aime pas trop le vide" },
        rire = { "La bagnole est morte", "perdu une portière", "ne demande pas", "perdu une chaussure", "Jason boude" },
    },
}
