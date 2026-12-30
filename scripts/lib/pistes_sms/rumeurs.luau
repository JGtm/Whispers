--!nonstrict
-- ATTENTION, REVELATIONS (legeres) : les rumeurs de Dex Malloy et d'Odette Quill, deux personnages crees pour ce mod.
-- Dex, 34 ans, ancien chauffeur de petits braqueurs, vend ses tuyaux et jure qu'il n'a rien dit.
-- Odette, 68 ans, plongeuse a la retraite, exagere tout et rit de ses propres histoires.
-- textes[langue][contact][theme] : plusieurs phrases par famille de lieux (theme, voir lieux.luau). Jamais un nom,
-- jamais ce qu'il y a a prendre. Chaque phrase doit convenir a tous les lieux de sa famille.
local Secrets = require("pistes_sms/lieux_secrets")
local M = {}

M.textes = {
    fr = {
        dex = {
            banque = {
                "Je connais un endroit où l'argent dort mieux que moi. Climatisation, plantes vertes, et un vigile qui regarde sa montre. Je dis ça, je dis rien.",
                "Un pote a voulu ouvrir un compte par ici. Il est ressorti avec des idées et un plan des sorties. Moi, j'ai juste tenu le volant. Avant. Il y a longtemps.",
                "Tu as vu les stylos attachés au comptoir ? Des gens qui attachent leurs stylos ont peur de quelque chose. Ils ont peut-être raison.",
                "Il y a une porte ronde, dans le quartier. Très lourde, très chère. On ne met pas une porte pareille devant un placard à balais.",
                "Je conduisais, moi. Je ne rentrais jamais. Mais je peux te dire que devant celle-là, on se gare facilement. C'est tout ce que je sais.",
                "Ils sourient beaucoup derrière leur vitre, dans le coin. C'est à cause de ce qu'il y a dans leur dos, à mon avis. Tu n'as rien lu.",
            },
            preteur = {
                "Un type du quartier achète des souvenirs de famille à des gens pressés. Il en a plein sa vitrine. Quelqu'un devrait lui rappeler ce que ça fait, d'être pressé.",
                "J'ai laissé une montre dans une boutique, pas loin. Vingt dollars. Elle en valait cent. Je ne suis pas rancunier. Je te donne juste l'information.",
                "Une guitare, trois alliances et une prothèse dans la même vitrine. Les gens laissent tout, là-dedans. Le patron, lui, garde tout en caisse.",
                "Je connais une boutique qui ne pose jamais de questions. Du coup, elle ne devrait pas trop en poser si quelqu'un passe. Enfin, moi, j'étais chez ma mère.",
            },
            bijoux = {
                "Ça brille tellement, dans une rue d'à côté, que je mets mes lunettes de soleil la nuit. Du verre. C'est fragile, le verre. Je te laisse y penser.",
                "Un gars qui voulait se marier m'a parlé des prix. J'ai ri. Puis j'ai regardé la porte. Puis j'ai arrêté de rire. Tu me suis ?",
                "Dans le secteur, il y a des petits coussins en velours mieux logés que moi. Avec des petites choses dessus. Je ne fais que décrire.",
                "J'ai un ami qui nettoie des vitrines. Il dit que c'est très mince. Il dit aussi qu'il n'est pas mon ami. Bref, c'est dans le coin.",
                "Ils ont mis du champagne pour les clients et une caméra qui clignote. Quand ça clignote comme ça, c'est du plastique. C'est ce qu'on m'a dit, hein.",
            },
            gang = {
                "Des voitures trop propres devant un endroit trop sale. Si j'étais toi, je passerais lentement. Si j'étais moi, je ne passerais pas du tout.",
                "Des livraisons la nuit, jamais de clients le jour. J'ai travaillé pour des commerces comme ça. Enfin, un cousin. Un cousin éloigné.",
                "Il y a des gars qui jouent aux cartes devant une porte, par ici. Toujours la même porte. Ils ne gardent pas les cartes, si tu vois ce que je veux dire.",
                "Un coin du quartier n'est sur aucune facture. Pas de courrier, pas de poubelles, beaucoup de monde. Je te l'offre, celle-là. La prochaine est payante.",
                "Je devais de l'argent à des gens d'à côté. Je leur en dois toujours, d'ailleurs. Donc s'il leur arrivait quelque chose, je serais très triste. Très.",
                "Ça sent bizarre dans le secteur. Chimique, ou végétal, ça dépend du vent. Et ceux qui vivent là n'ouvrent jamais les fenêtres. Curieux, non ?",
                "On m'a dit de ne plus traîner dans une certaine rue. Très poliment. Avec une batte. Il doit y avoir quelque chose de joli, au bout.",
                "Ils comptent leurs billets à la main, faute de machine. Un ami l'a vu par la fenêtre. Il court vite, mon ami. Toi aussi, j'espère.",
            },
        },
        odette = {
            epave = {
                "Ma vieille mer a le ventre plein, par ici ! Un bateau grand comme un stade ! Bon, comme un autobus. Mais on n'a jamais fini de le vider.",
                "J'ai plongé là-dessous en 79. J'y ai laissé une palme et un fiancé. Le reste du chargement y est encore, à mon avis. La palme aussi.",
                "Les vieux capitaines ne savaient pas nager, tu le savais ? Alors quand ça coulait, ça coulait avec tout. Regarde l'eau, dans les parages. Elle garde bien.",
                "Une nuit, l'eau brillait d'en dessous. Comme une fête au fond ! Mon médecin dit que c'est l'azote. Mon médecin n'a jamais rien trouvé.",
                "Mes poumons ont pris leur retraite, pas ma mémoire. Il y a du bois très ancien sous ces vagues. Et du bois ancien, ça transporte rarement des salades.",
                "Trois tempêtes, deux jurons, un naufrage. C'est comme ça que mon grand-père racontait ce coin de mer. Il montrait le large, et il se frottait les mains.",
            },
        },
    },
    en = {
        dex = {
            banque = {
                "I know a place where money sleeps better than I do. Air conditioning, potted plants, and a guard who keeps checking his watch. I'm just talking.",
                "A buddy tried to open an account around here. He came out with ideas and a map of the exits. Me, I just held the wheel. Back then. Long time ago.",
                "Ever notice the pens chained to the counter? People who chain their pens are afraid of something. Maybe they've got a point.",
                "There's a round door in this neighborhood. Very heavy, very expensive. Nobody puts a door like that on a broom closet.",
                "I was the driver. I never went in. But I can tell you that parking is easy in front of that one. That's all I know.",
                "They smile a lot behind the glass around here. It's because of what's behind their backs, if you ask me. You didn't read this.",
            },
            preteur = {
                "Some guy around here buys family heirlooms from people in a hurry. His window is full of them. Somebody should remind him how it feels to be in a hurry.",
                "I left a watch in a shop not far from here. Twenty bucks. It was worth a hundred. I don't hold grudges. I'm just passing on information.",
                "A guitar, three wedding rings and a fake leg in the same window. People leave everything in there. The owner keeps it all in the register.",
                "I know a shop that never asks questions. So it shouldn't ask too many if somebody drops by. Anyway, I was at my mother's.",
            },
            bijoux = {
                "One street around here shines so bright I wear sunglasses at night. That's glass. Glass is fragile. I'll let you think about it.",
                "A guy who wanted to get married told me about the prices. I laughed. Then I looked at the door. Then I stopped laughing. You follow?",
                "There are little velvet cushions around here living better than me. With little things on top. I'm only describing.",
                "I've got a friend who cleans display windows. He says they're very thin. He also says he's not my friend. Anyway, it's close.",
                "They've got champagne for the customers and a camera that blinks. When it blinks like that, it's plastic. That's what I heard, okay?",
            },
            gang = {
                "Cars that are too clean in front of a place that's too dirty. If I were you, I'd drive by slow. If I were me, I wouldn't drive by at all.",
                "Deliveries at night, never a customer in the daytime. I used to work for places like that. I mean, a cousin did. A distant cousin.",
                "Some guys around here play cards in front of a door. Always the same door. It's not the cards they're guarding, if you see what I mean.",
                "One spot in this area isn't on any bill. No mail, no trash, lots of people. This one's on the house. You pay for the next one.",
                "I owed some people around here money. I still do, actually. So if something happened to them, I'd be very sad. Very.",
                "It smells funny around here. Chemical, or leafy, depends on the wind. And the people who live there never open a window. Weird, right?",
                "I was told to stop hanging around a certain street. Very politely. With a bat. There must be something pretty at the end of it.",
                "They count their bills by hand because they don't have a machine. A friend saw it through the window. He runs fast, my friend. I hope you do too.",
            },
        },
        odette = {
            epave = {
                "My old sea has a full belly around here! A ship as big as a stadium! Okay, as a bus. But nobody ever finished emptying it.",
                "I dove down there in '79. I lost a fin and a fiancé. The rest of the cargo is still there, if you ask me. So is the fin.",
                "Old captains couldn't swim, did you know that? So when a ship went down, it went down with everything. Look at the water around here. It keeps things.",
                "One night, the water was glowing from below. Like a party at the bottom! My doctor says it was the nitrogen. My doctor never found anything.",
                "My lungs are retired, my memory isn't. There's some very old wood under those waves. And old wood didn't sail around carrying lettuce.",
                "Three storms, two curses, one shipwreck. That's how my grandfather told the story of this stretch of sea. He'd point at the waves and rub his hands.",
            },
        },
    },
    es = {
        dex = {
            banque = {
                "Conozco un sitio donde el dinero duerme mejor que yo. Aire acondicionado, plantas y un guardia que mira mucho el reloj. Yo solo lo comento.",
                "Un colega quiso abrir una cuenta por aquí. Salió con ideas y un plano de las salidas. Yo solo llevaba el volante. Antes. Hace mucho.",
                "¿Has visto los bolígrafos atados al mostrador? Quien ata sus bolígrafos tiene miedo de algo. A lo mejor tiene razón.",
                "Hay una puerta redonda en el barrio. Muy pesada, muy cara. Nadie pone una puerta así para guardar escobas.",
                "Yo conducía. Nunca entraba. Pero te puedo decir que delante de ese sitio se aparca muy bien. Es todo lo que sé.",
                "Sonríen mucho detrás del cristal, por aquí. Será por lo que tienen a la espalda, digo yo. Tú no has leído nada.",
            },
            preteur = {
                "Un tipo del barrio compra recuerdos de familia a gente con prisa. Tiene el escaparate lleno. Alguien debería recordarle lo que es tener prisa.",
                "Dejé un reloj en una tienda, no muy lejos. Veinte dólares. Valía cien. No soy rencoroso. Solo te paso la información.",
                "Una guitarra, tres alianzas y una pierna falsa en el mismo escaparate. La gente lo deja todo ahí. El dueño lo guarda todo en la caja.",
                "Conozco una tienda que nunca hace preguntas. Así que tampoco debería hacer muchas si alguien se pasa. En fin, yo estaba con mi madre.",
            },
            bijoux = {
                "Hay una calle por aquí que brilla tanto que llevo gafas de sol de noche. Es cristal. El cristal es frágil. Te dejo pensarlo.",
                "Uno que quería casarse me habló de los precios. Me reí. Luego miré la puerta. Luego dejé de reírme. ¿Me sigues?",
                "Por la zona hay cojincitos de terciopelo que viven mejor que yo. Con cositas encima. Yo solo describo.",
                "Tengo un amigo que limpia escaparates. Dice que son muy finos. También dice que no es mi amigo. En fin, está por aquí.",
                "Tienen champán para los clientes y una cámara que parpadea. Cuando parpadea así, es de plástico. Eso me han dicho, ¿eh?",
            },
            gang = {
                "Coches demasiado limpios delante de un sitio demasiado sucio. Si yo fuera tú, pasaría despacio. Siendo yo, no pasaría.",
                "Entregas de noche, ningún cliente de día. Trabajé para negocios así. Bueno, un primo. Un primo lejano.",
                "Hay unos tipos que juegan a las cartas delante de una puerta, por aquí. Siempre la misma puerta. No vigilan las cartas, ya me entiendes.",
                "Un rincón de la zona no aparece en ninguna factura. Sin correo, sin basura, con mucha gente. Esta te la regalo. La próxima se paga.",
                "Le debía dinero a gente de por aquí. Bueno, todavía se lo debo. Así que si les pasara algo, me pondría muy triste. Muchísimo.",
                "Huele raro por la zona. A química, o a planta, según el viento. Y los que viven ahí nunca abren las ventanas. Curioso, ¿no?",
                "Me dijeron que no volviera a cierta calle. Con mucha educación. Y con un bate. Algo bonito tiene que haber al final.",
                "Cuentan los billetes a mano, porque no tienen máquina. Un amigo lo vio por la ventana. Mi amigo corre mucho. Espero que tú también.",
            },
        },
        odette = {
            epave = {
                "¡Mi viejo mar tiene la barriga llena por aquí! ¡Un barco grande como un estadio! Bueno, como un autobús. Pero nadie terminó de vaciarlo.",
                "Me sumergí ahí abajo en el 79. Perdí una aleta y un novio. El resto de la carga sigue ahí, creo yo. La aleta también.",
                "Los viejos capitanes no sabían nadar, ¿lo sabías? Así que cuando se hundían, se hundían con todo. Mira el agua por aquí. Guarda bien las cosas.",
                "Una noche, el agua brillaba desde abajo. ¡Como una fiesta en el fondo! Mi médico dice que era el nitrógeno. Mi médico nunca encontró nada.",
                "Mis pulmones se jubilaron, mi memoria no. Hay madera muy antigua debajo de esas olas. Y la madera antigua no viajaba cargada de lechugas.",
                "Tres tormentas, dos maldiciones, un naufragio. Así contaba mi abuelo este trozo de mar. Señalaba las olas y se frotaba las manos.",
            },
        },
    },
}

M.contacts = {
    dex = { id = "dex", nom = "Dex Malloy", langues = {
        fr = {
            type = "Coups à prendre", role = "Indic",
            debuts = { "C'est pas moi qui t'écris.", "Tu as deux minutes ? Moi, une.", "Bon. Celle-là, elle est fraîche.", "Tu ne me connais pas, d'accord ?", "J'ai un truc. Enfin, j'ai rien du tout." },
            fins = { "Je nierai tout.", "On ne s'est jamais parlé.", "Tu me devras un petit quelque chose.", "Efface. Non, vraiment, efface.", "Moi, je dormais." },
            reactions = { "Je n'ai rien vu, rien entendu. Combien ?", "Je le savais. Enfin non, je ne savais rien du tout.", "Propre. Et mon pourcentage ? On en reparle.", "On m'a déjà posé des questions. J'ai dit que j'étais au cinéma.", "Tu vois ? Dex ne ment jamais. Sauf aux flics." },
            precision = { "Par là. Je n'ai rien montré du doigt.", "Regarde ta carte. Vite, avant que je change d'avis.", "Dans ce coin. Ça fera un petit pourcentage de plus.", "J'ai réduit la zone. Un peu, je ne suis pas un saint.", "Quelque part là-dedans. J'ai une réputation à protéger.", "Ce quartier-là. Et ce n'est pas moi qui l'ai dit." },
            resserre = { "OK, OK. Là. Tu veux que je conduise, aussi ?", "J'ai resserré. Si on demande, je n'existe pas.", "C'est là, presque. Après, je serais complice.", "Regarde le petit cercle. Et oublie mon prénom.", "Tu me coûtes cher en risques. C'est là.", "Voilà. Plus précis, il faudrait que je témoigne." },
            bloque = { "L'adresse exacte. Là, je suis officiellement complice.", "C'est ce point-là. Mon pourcentage vient de doubler.", "Bon, je dis tout. Tu ferais un très mauvais flic.", "Pile là. Tu veux aussi que je te tienne la porte ?", "Voilà l'endroit, au mètre près ou presque. Efface ce message.", "Sur ta carte, en plein dessus. On ne s'est jamais parlé." },
            plus_tard = { "Ça marche. L'info refroidit, je te préviens.", "👍", "Comme tu veux. J'ai d'autres clients. Enfin, un.", "OK. Je reste joignable. Pas longtemps.", "Pas de souci. Je me fais discret.", "Ok 👌" },
            nouvelles = { "Alors, ça roule ?", "T'es toujours sur le coup ?", "Du neuf ? Je demande pour un ami." },
            doute = { "C'est fait ? Pour de vrai ?", "Attends. Tu dis ça sérieusement ?", "Tu confirmes ? Je compte ma part, là." },
            erreur = { "Aïe. J'avais déjà dépensé ma part.", "OK, on respire. L'info tient toujours.", "Pas de souci. Officiellement, tu n'as rien dit.", "Ça m'arrive tout le temps. Enfin, à un ami." },
        },
        en = {
            type = "Easy scores", role = "Snitch",
            debuts = { "This isn't me texting you.", "Got two minutes? I've got one.", "Okay. This one's fresh.", "You don't know me, all right?", "I've got something. I mean, I've got nothing." },
            fins = { "I'll deny everything.", "We never talked.", "You'll owe me a little something.", "Delete this. No, really, delete it.", "Me, I was asleep." },
            reactions = { "I saw nothing, I heard nothing. How much?", "I knew it. I mean no, I knew nothing at all.", "Clean. What about my cut? We'll talk.", "People already asked me questions. I said I was at the movies.", "See? Dex never lies. Except to cops." },
            precision = { "Over there. I didn't point at anything.", "Look at your map. Quick, before I change my mind.", "In that area. That adds a little to my cut.", "I made the area smaller. A little. I'm no saint.", "Somewhere in there. I have a reputation to protect.", "That neighborhood. And you didn't hear it from me." },
            resserre = { "Okay, okay. There. Want me to drive, too?", "I narrowed it down. If they ask, you found it yourself.", "It's there, almost. Any closer and I'm an accomplice.", "Look at the small circle. And forget my first name.", "You're costing me a lot of risk. It's there.", "There you go. Any closer and I'd have to testify." },
            bloque = { "The exact address. Now I'm officially an accomplice.", "It's that spot. My cut just doubled.", "Fine, I'm telling you everything. You'd make a terrible cop.", "Right there. Want me to hold the door, too?", "That's the place, give or take a few feet. Delete this text.", "On your map, dead center. We never spoke." },
            plus_tard = { "Works for me. The tip's getting cold, just so you know.", "👍", "Up to you. I've got other clients. Well, one.", "Ok. You can reach me. Not for long.", "No problem. I'm lying low.", "Ok 👌" },
            nouvelles = { "So, we good?", "You still on it?", "Anything new? Asking for a friend." },
            doute = { "It's done? For real?", "Hold on. You mean it?", "Can you confirm? I'm counting my cut here." },
            erreur = { "Man. I'd already spent my cut.", "Ok, breathe. The tip still stands.", "No problem. Officially, you never said a thing.", "Happens to me all the time. I mean, to a friend." },
        },
        es = {
            type = "Golpes fáciles", role = "Soplón",
            debuts = { "No soy yo quien te escribe.", "¿Tienes dos minutos? Yo, uno.", "Vale. Esta está fresquita.", "Tú no me conoces, ¿de acuerdo?", "Tengo algo. Bueno, no tengo nada." },
            fins = { "Lo negaré todo.", "Tú y yo nunca hablamos.", "Me deberás algún detallito.", "Bórralo. No, en serio, bórralo.", "Yo estaba durmiendo." },
            reactions = { "No he visto nada, no he oído nada. ¿Cuánto?", "Lo sabía. Bueno, no, yo no sabía nada.", "Limpio. ¿Y mi parte? Ya hablaremos.", "Ya me han hecho preguntas. Dije que estaba en el cine.", "¿Ves? Dex nunca miente. Salvo a la poli." },
            precision = { "Por ahí. Yo no he señalado nada.", "Mira tu mapa. Rápido, antes de que me arrepienta.", "En esa zona. Eso sube un poco mi parte.", "He reducido la zona. Un poco, que no soy un santo.", "En algún sitio de ahí. Tengo una reputación que cuidar.", "Ese barrio. Y no lo he dicho yo." },
            resserre = { "Vale, vale. Ahí. ¿También quieres que conduzca?", "Lo he reducido. Si preguntan, yo no existo.", "Es ahí, casi. Un paso más y soy cómplice.", "Mira el círculo pequeño. Y olvida mi nombre.", "Me sales caro en riesgos. Es ahí.", "Ya está. Con más detalle tendría que declarar." },
            bloque = { "La dirección exacta. Ahora soy cómplice oficialmente.", "Es ese punto. Mi parte acaba de duplicarse.", "Venga, lo cuento todo. Serías muy mal policía.", "Justo ahí. ¿También quieres que te sujete la puerta?", "Ese es el sitio, metro más, metro menos. Borra este mensaje.", "En tu mapa, justo en el centro. Nunca hemos hablado." },
            plus_tard = { "Vale. La información se enfría, te aviso.", "👍", "Como quieras. Tengo otros clientes. Bueno, uno.", "Ok. Estoy localizable. No mucho tiempo.", "Sin problema. Me hago el invisible.", "Ok 👌" },
            nouvelles = { "¿Y? ¿Todo en marcha?", "¿Sigues en ello?", "¿Algo nuevo? Pregunto por un amigo." },
            doute = { "¿Ya está? ¿De verdad?", "Espera. ¿Lo dices en serio?", "¿Me lo confirmas? Estoy contando mi parte." },
            erreur = { "Vaya. Ya me había gastado mi parte.", "Ok, respira. El soplo sigue en pie.", "Sin problema. Oficialmente, no has dicho nada.", "Me pasa siempre. Bueno, a un amigo." },
        },
    } },
    odette = { id = "odette", nom = "Odette Quill", langues = {
        fr = {
            type = "Trésors et merveilles", role = "Plongeuse à la retraite",
            debuts = { "Assieds-toi, j'en ai une bonne !", "Je t'ai déjà raconté celle-là ? Tant pis.", "Ah, tu tombes bien !", "Ça, c'est une histoire vraie. Presque toute.", "Écoute un peu la vieille Odette, mon trésor." },
            fins = { "Et je n'exagère même pas !", "Parole de plongeuse.", "Si je mens, que la mer me garde.", "Tu me raconteras, hein ?", "Ah, si j'avais encore mes genoux !" },
            reactions = { "HA ! Je le savais ! Et encore, je n'avais pas tout dit !", "Tu l'as vu ! Il était grand comme ça, hein ?", "Voilà une histoire de plus. Dans la mienne, il y aura un requin.", "Ça me rajeunit de dix ans. Il m'en reste cinquante-huit.", "Magnifique ! La prochaine fois, j'apporte le rhum." },
            precision = { "Par là ! À un ou deux océans près.", "J'ai rétréci le rond sur ta carte. Il reste de quoi chercher !", "Dans ces parages. J'y retournerais les yeux fermés. C'est peut-être le problème.", "Cherche de ce côté. La mémoire, c'est comme la marée.", "Quelque part là-dedans, foi d'Odette !", "C'est grand ? Oui. C'est ça, l'aventure !" },
            resserre = { "Bon, bon. Juste là. Tu as gâché mon suspense !", "Voilà, le petit rond. Même mes genoux y arriveraient.", "Tout près de là. Ouvre grand les yeux !", "Voilà, sur ta carte. De mon temps, on n'en avait pas !", "C'est là. Si tu passes à côté, je viens moi-même.", "Tu brûles ! Regarde ce coin-là, tranquillement." },
            bloque = { "Je pose ma canne dessus : c'est là, exactement là !", "Tu abandonnes ? Moi, à ton âge... Bon, c'est ce point.", "L'endroit exact ! Et voilà, plus de suspense.", "J'ai ressorti mon vieux carnet. C'est écrit : là.", "Au centre du rond, cette fois. Promis, foi d'Odette !", "Là ! Si tu ne trouves pas, prends mes lunettes." },
            plus_tard = { "Ça attend depuis des années, ça attendra bien encore !", "👍", "Prends ton temps, mon trésor. La mer ne ferme pas.", "D'accord ! J'ai d'autres histoires au chaud.", "Pas de souci. Je répète la fin en attendant.", "Ok 👌" },
            nouvelles = { "Alors, mon trésor, tu t'amuses ?", "Raconte ! Du nouveau ?", "Je pense à toi. Ça avance ?" },
            doute = { "Tu y étais, mon trésor ? Vraiment ?", "Vraiment ? Tu l'as vu, de tes yeux ?", "Oh ! C'est vrai, ça ?" },
            erreur = { "Oh, un faux départ ! J'adore, ça fait durer l'histoire.", "Je garde le final pour plus tard, alors.", "Ça arrive, mon trésor. Même aux grandes légendes.", "J'avais déjà commencé à l'embellir. Tant pis !" },
        },
        en = {
            type = "Treasures and wonders", role = "Retired diver",
            debuts = { "Sit down, I've got a good one!", "Did I tell you this one already? Too bad.", "Ah, perfect timing!", "Now this is a true story. Most of it.", "Listen to old Odette for a minute, honey." },
            fins = { "And I'm not even exaggerating!", "Diver's honor.", "If I'm lying, let the sea keep me.", "You'll tell me about it, right?", "Ah, if I still had my knees!" },
            reactions = { "HA! I knew it! And I didn't even tell you everything!", "You saw it! It was this big, right?", "That's one more story. In my version, there'll be a shark.", "That makes me ten years younger. Only fifty-eight to go.", "Beautiful! Next time, I'm bringing the rum." },
            precision = { "Over there! Give or take an ocean.", "I shrank the circle on your map. Still plenty to search!", "Around those parts. I could go back with my eyes closed. Maybe that's the problem.", "Look on that side. Memory is like the tide.", "Somewhere in there, Odette's word!", "Is it big? Yes. That's what makes it an adventure!" },
            resserre = { "Fine, fine. Right there. You ruined my suspense!", "There, the small circle. Even my knees could make it.", "Very close to there. Keep your eyes wide open!", "There, on your map. In my day, we didn't have one!", "It's there. If you miss it, I'm coming myself.", "You're getting warm! Look around that corner, nice and easy." },
            bloque = { "I'm putting my cane right on it: there, exactly there!", "Giving up? At your age, I... Fine, it's that spot.", "The exact spot! There goes the suspense.", "I dug out my old notebook. It says: right there.", "In the middle of the circle, this time. Odette's word!", "There! If you can't find it, borrow my glasses." },
            plus_tard = { "It's been waiting for years, it can wait some more!", "👍", "Take your time, honey. The sea never closes.", "All right! I've got other stories simmering.", "No problem. I'll rehearse the ending meanwhile.", "Ok 👌" },
            nouvelles = { "So, honey, having fun?", "Tell me everything! Any news?", "Thinking of you. How's it going?" },
            doute = { "You went there, honey? Really?", "Really? You saw it with your own eyes?", "Oh! Is that true?" },
            erreur = { "Oh, a false start! I love it, it makes the story longer.", "I'll save the ending for later, then.", "It happens, honey. Even to legends.", "I'd already started embellishing it. Oh well!" },
        },
        es = {
            type = "Tesoros y maravillas", role = "Buceadora jubilada",
            debuts = { "¡Siéntate, que tengo una buena!", "¿Esta ya te la conté? Da igual.", "¡Ah, llegas en buen momento!", "Esta historia es verdad. Casi toda.", "Escucha un poco a la vieja Odette, corazón." },
            fins = { "¡Y ni siquiera exagero!", "Palabra de buceadora.", "Si miento, que el mar me guarde.", "Me lo contarás, ¿verdad?", "¡Ay, si aún tuviera mis rodillas!" },
            reactions = { "¡JA! ¡Lo sabía! ¡Y eso que no te lo dije todo!", "¡Lo viste! Era así de grande, ¿eh?", "Una historia más. En la mía habrá un tiburón.", "Esto me quita diez años. Me quedan cincuenta y ocho.", "¡Magnífico! La próxima vez llevo yo el ron." },
            precision = { "¡Por ahí! Océano más, océano menos.", "Achiqué el círculo de tu mapa. ¡Todavía queda donde buscar!", "Por esos lados. Volvería con los ojos cerrados. Quizá ese sea el problema.", "Busca por ese lado. La memoria es como la marea.", "En algún sitio de ahí, ¡palabra de Odette!", "¿Es grande? Sí. ¡En eso consiste la aventura!" },
            resserre = { "Bueno, bueno. Justo ahí. ¡Me estropeaste el suspense!", "Ahí, el círculo pequeño. Hasta mis rodillas llegarían.", "Muy cerca de ahí. ¡Abre bien los ojos!", "Ahí lo tienes, en tu mapa. ¡En mis tiempos no había!", "Es ahí. Si no lo ves, voy yo misma.", "¡Caliente, caliente! Mira por ese rincón, con calma." },
            bloque = { "Pongo mi bastón encima: ¡es ahí, exactamente ahí!", "¿Te rindes? Yo, a tu edad... Bueno, es ese punto.", "¡El sitio exacto! Se acabó el suspense.", "He sacado mi vieja libreta. Lo pone claro: ahí.", "En el centro del círculo, esta vez. ¡Palabra de Odette!", "¡Ahí! Si no lo encuentras, te presto mis gafas." },
            plus_tard = { "Lleva años esperando, ¡puede esperar un poco más!", "👍", "Tómate tu tiempo, corazón. El mar no cierra.", "¡Vale! Tengo otras historias a fuego lento.", "Sin problema. Mientras, ensayo el final.", "Ok 👌" },
            nouvelles = { "¿Y, corazón, te diviertes?", "¡Cuéntame! ¿Novedades?", "Pienso en ti. ¿Cómo va?" },
            doute = { "¿Fuiste, corazón? ¿De verdad?", "¿En serio? ¿Lo viste con tus propios ojos?", "¡Oh! ¿Eso es verdad?" },
            erreur = { "¡Oh, una salida en falso! Me encanta, así dura más la historia.", "Me guardo el final para luego, entonces.", "Eso pasa, corazón. Hasta a las leyendas.", "Ya había empezado a adornarla. ¡Qué se le va a hacer!" },
        },
    } },
}

-- Le texte de chaque lieu : le sien s'il en a un (lieux secrets), sinon les phrases de sa famille, l'une apres l'autre.
-- "fin:" + numero : ce que repond le contact une fois ce lieu vu.
function M.repartir(lieux)
    local textes = {}
    for langue, contacts in M.textes do
        textes[langue] = {}
        for genre, familles in contacts do
            local rangs, choisis = {}, {}
            for _, p in lieux[genre] do
                local code = string.sub(p.id, 3, 8)
                if p.secret then
                    choisis[code], choisis["fin:" .. code] = Secrets[code][langue][1], Secrets[code][langue][2]
                else
                    local famille = familles[p.theme]
                    local rang = rangs[p.theme] or 0
                    rangs[p.theme] = rang + 1
                    choisis[code] = famille[rang % #famille + 1]
                end
            end
            textes[langue][genre] = choisis
        end
    end
    return textes
end

return M
