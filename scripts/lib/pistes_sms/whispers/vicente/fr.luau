-- Vicente Arroyo, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Lecture", role = "Correcteur à la retraite",
        debuts = { "Bonjour, c'est Vicente.", "J'ai du nouveau pour votre bibliothèque.", "Je viens de retrouver une note.", "Voici une adresse, si mes notes sont à jour.", "Avez-vous un moment ?" },
        fins = { "Bonne lecture.", "Ne cornez pas les pages.", "Dites-moi si vous trouvez une coquille.", "Je vous laisse chercher.", "V. Arroyo" },
        reactions = { "Très bien. Je le raye de ma liste (proprement, à la règle).", "Parfait. Lisez aussi les petites lignes.", "Bonne nouvelle. J'étais sûr de l'adresse, mais on doute toujours.", "Merci de m'avoir prévenu. Peu de gens le font.", "Excellent. Vous me direz ce que vous en pensez.", "Voilà une journée bien employée." },
    },
    voix = {
        tics = { "J'ai trouvé une faute sur une boîte de céréales. J'ai écrit à la marque.", "Mon crayon rouge est usé, j'en taille un autre.", "Le facteur est passé. Trois publicités, onze erreurs.", "Un instant, je cherche mes lunettes. Elles sont sur mon nez.", "Je relis ce message une dernière fois avant de l'envoyer.", "Le journal d'aujourd'hui a deux pages 7." },
        encore = { "Vous lisez plus que toute mon ancienne rédaction.", "Il va vous falloir une étagère.", "J'ai commencé un catalogue à votre nom.", "Encore une bonne trouvaille. Je ne m'en lasse pas.", "Votre constance me fait plaisir.", "À ce rythme, c'est vous qui allez me conseiller." },
        lot = { "J'ai plusieurs titres, dans l'ordre où je les ai notés.", "Voici une petite liste. Je l'ai relue.", "Prenez de quoi noter.", "J'ai rangé mes fiches, et il y en avait plus que prévu." },
        epuise = { "Je n'ai plus rien à vous signaler.", "Mes fiches sont vides pour l'instant.", "Rien de neuf. Je relis de vieux numéros.", "Vous avez tout. Je dois refaire ma liste." },
    },
    jason = {
        magazines = { "Je l'ai trouvé. Je regarde surtout les photos.", "C'est lu.", "Trouvé. Y a des taches de café dessus.", "J'ai mis la main dessus.", "T'avais raison pour l'endroit.", "Je l'ai lu debout, sur place.", "Trouvé. J'ai sauté les pubs.", "Ok, je l'ai. C'était où tu disais." },
        bd = { "J'ai lu la BD. J'en lisais quand j'étais petit.", "Trouvée. Les dessins sont bien.", "Je l'ai. Lucia veut la lire après moi.", "C'est bon, je l'ai lue dans la voiture.", "Trouvé. J'ai rien compris à l'histoire.", "Je l'ai. Il manque un coin de page.", "Ok, lue. Le méchant est pas mal.", "Trouvé. Ça m'a rappelé des trucs." },
        livres = { "J'ai trouvé la boîte. J'ai pris le livre.", "Je l'ai. J'ai pas encore commencé.", "Trouvé. C'est une bonne idée, ces boîtes.", "J'ai le bouquin. Il est épais.", "Ok, trouvé. Je le lirai au ponton.", "Je l'ai. J'ai lu le dos, déjà.", "Trouvé. Faudra que je le ramène ?", "J'y suis passé. J'ai le livre." },
    },
    lucia = {
        magazines = { "Trouvé ! Je le lis à table, Jason râle.", "Je l'ai. J'ai trop aimé la dernière page.", "C'est lu, et j'ai corné une page. Pardon, Vicente.", "Je l'ai lu à voix haute à Jason. Il dormait.", "Trouvé ! J'ai gardé la couverture.", "J'ai trouvé. J'avais l'impression qu'on me regardait.", "Je l'ai ! Je me sens hyper cultivée.", "C'est bon, je l'ai. Y avait des mots compliqués." },
        bd = { "J'adore ! Y en a d'autres ?", "Je l'ai lue genre en dix minutes.", "Trouvée ! J'ai fait toutes les voix.", "Lue. La fin m'a tuée.", "Je l'ai ! Je suis l'héroïne, c'est évident.", "Trouvé. J'ai lu par-dessus l'épaule de Jason.", "Trop bien dessiné. Merci, Vicente.", "C'est lu. Je veux la suite, vite." },
        livres = { "J'ai trouvé la boîte, elle est adorable !", "J'ai le livre. C'est quoi qu'il faut lire après ?", "Trouvé ! J'ai lu la fin en premier.", "Je l'ai. Je vais le lire dans mon bain.", "C'est trop mignon, ces petites boîtes.", "J'ai le bouquin ! Trois chapitres déjà.", "Trouvé. Une voisine m'a raconté toute l'histoire.", "Je l'ai. J'ai pleuré page 30, bravo." },
    },
    au_revoir = {
        ecrira = { "Je vous écrirai quand j'aurai un autre titre.", "Je vous laisse, j'ai un article à finir.", "À bientôt. Je retourne à mes fiches." },
        dispo = { "Vous pouvez m'écrire, je réponds avec la ponctuation.", "Je suis chez moi, avec une pile de journaux.", "Passez une bonne journée." },
    },
    presente = {
        "Permettez-moi de me présenter : Vicente Arroyo, correcteur de presse à la retraite. Je tiens une longue liste de lectures (avec les adresses). J'ai malheureusement signalé à ces commerces les fautes de leurs enseignes, et on ne m'y laisse plus entrer.\nIriez-vous à ma place ?",
    },
    echanges = {
        rire = { "J'ai ri. Seul, dans ma cuisine.", "Celle-là, je la note.", "C'est drôle, et la phrase est bien construite." },
        emu = { "Votre message me touche. Je vais le garder.", "C'est aimable à vous.", "Je ne sais pas quoi corriger là-dedans. Merci." },
        choc = { "Asseyez-vous un moment, et buvez quelque chose.", "C'est de l'encre, rien de plus. Rassurez-vous.", "Cela m'a fait le même effet, la première fois." },
        fier = { "Une phrase pareille se passe de correction.", "Je vous l'accorde volontiers.", "Bien. Je mets une note dans la marge." },
    },
    tons = {
        fier = { "hyper cultivée", "Je suis l'héroïne" },
        emu = { "Ça m'a rappelé des trucs", "Merci, Vicente", "elle est adorable", "une bonne idée, ces boîtes", "trop mignon" },
        choc = { "La fin m'a tuée", "J'ai pleuré page 30" },
        rire = { "Il dormait", "J'ai rien compris", "Jason râle", "toutes les voix", "lu la fin en premier" },
    },
}
