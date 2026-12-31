--!nonstrict
-- ATTENTION, REVELATIONS : ce fichier parle des missions annexes du jeu.
--
-- Astuces de Rita Calloway et de Wendell Pike, deux personnages crees pour ce mod. Celles de Dex Malloy et d'Odette Quill
-- viennent de lieux.luau (ou) et de rumeurs.luau (quoi) ; ce fichier les ajoute a la fin.
-- Une astuce reste vague : jamais un nom de mission, jamais ce qu'il faut faire.
-- Lieux de depart : Side Mission Markers, (c) 2026 Peron4TheWin, licence MIT
-- (github.com/Peron4TheWin/SideMissionMarkers), d'apres les cartes de GTA Base.
local Lieux = require("pistes_sms/lieux")
local Rumeurs = require("pistes_sms/rumeurs")

local M = {}

-- id : "a_" puis 6 caracteres, comme les autres pistes. points : les departs possibles.
-- icone : ce que le texte laisse deja deviner, rien de plus. m : les missions du jeu dont les compteurs disent si c'est deja fait. Les autres sont des rencontres,
-- sans compteur connu. heures : { de, a }, quand il ne s'y passe rien le reste du temps ; le texte doit alors le dire. Quand les
-- guides se contredisent, le texte donne l'heure sure, et heures la plage la plus large : elle ne sert qu'a reconnaitre. Identifiants : NotHGM/gta6-hash-database (MIT) et le catalogue de lieux de VISE.
-- apres : la rumeur attend qu'une de ces missions de l'histoire soit finie (jeu.finie). La premiere est celle qui l'ouvre,
-- d'apres les guides ; les autres viennent forcement plus tard, au cas ou le jeu ne compterait pas la premiere. Quand les
-- guides se contredisent, la plus tardive. Sans apres : ouverte des le debut, ou aucune condition connue.
-- Numeros : joaat des noms de common.rpf/data/missions.meta.
local FIN_2, FIN_3, FIN_4 = 0x44457A80, 0xE9816D77, 0x37108FFC -- la derniere grande mission des chapitres 2, 3 et 4
local CHAPITRE_2 = { 0xF59BC26A, 0x3C9B93B4, FIN_2, FIN_3, FIN_4 }
local CHAPITRE_3 = { FIN_2, 0xD1E3E73E, FIN_3, FIN_4 }
local PRETEURS = { 0x2C9251AD, FIN_2, FIN_3, FIN_4 }
local BANQUES = { 0x75C603D9, FIN_3, FIN_4 }
local THEMES = { preteur = PRETEURS, banque = BANQUES, bijoux = BANQUES } -- ceux de Dex, voir lieux.luau
M.etapes = { CHAPITRE_2, PRETEURS, CHAPITRE_3, BANQUES } -- dans l'ordre de l'histoire, pour le journal

M.pistes = {
    wendell = {
        { id = "a_wend01", icone = "patte", m = { 0xCC35FE30 }, points = { { -2029, -5660, 2 }, { -2134, -5522, 5 }, { -2691.4, -6153.5, 5 }, { -2244.6, -5263.2, 2 }, { -2598, -3890, 2 } } },
        { id = "a_wend02", icone = "code", m = { 0xD4F31CF4 }, points = {
            { -2519, -4601, 0 }, { -958, -4003, 5 }, { -2022, 3911, 24 }, { -4478, 2559, 10 }, { -4085, -3023, 5 }, { -5383, 258, 5 }, { -6132, 5274, 27 },
            { -6319.7, 4085, 22 }, { 1409, 1741, 5 }, { -3152, 5948, 177 }, { -5755.3, 6628.8, 13 }, { -6788, -1042, 5 }, { -3814, -2660, 13 }, { 245, 4994, 5 },
            { -1109, 6499, 30 }, { -346, 1512, 2 }, { -3997, 2121, 5 }, { -819, -558, 2 }, { -794, 903, 2 }, { -1332, 542, 2 }, { -2974, -3056, 13 },
            { -2854, 8044, 5 }, { 178, 2912, 2 }, { -4599, 2632, 16 }, { -3867.2, 711.4, 5 },
        } },
        { id = "a_wend03", icone = "rencontre", points = { { -2527, 5451, 35 } } },
        { id = "a_wend04", icone = "lune", apres = CHAPITRE_2, heures = { 21, 6 }, points = {
            { -5740, 3338, 69 }, { -5634, 5743, 94 }, { -5623, 3599, 82 }, { -4487, 2605, 10 }, { -5451, 4850, 2 }, { -5471, 2451, 46 }, { -5689, 4205, 27 },
            { -1360, 4040, 46 }, { -5789, 3702, 77 },
        } },
        { id = "a_wend05", icone = "fantome", heures = { 20, 4 }, points = { { -6337, 4373, 13 } } },
        { id = "a_wend06", icone = "rencontre", points = { { -5677, 6806, 8 }, { -1891, 7936, 2 }, { -1248, 7026, 27 } } },
        { id = "a_wend07", icone = "rencontre", apres = CHAPITRE_3, points = { { -361, -78, 2 } } },
        { id = "a_wend08", icone = "oeil", apres = CHAPITRE_2, m = { 0x06B37FF4 }, points = { { -5308.6, 1096.4, 58 }, { -5342, 3458, 66 } } },
    },
    rita = {
        { id = "a_rita01", icone = "rencontre", apres = CHAPITRE_2, m = { 0xD1D619DD, 0x82C3E446, 0x8037DF2A }, points = { { -5368, 3474, 66 } } },
        { id = "a_rita02", icone = "rencontre", points = { { -1396, 7056, 33 } } },
        { id = "a_rita03", icone = "rencontre", m = { 0xC66E8B4E }, points = { { -6942.2, 201.2, 13 } } },
        { id = "a_rita04", icone = "rencontre", apres = CHAPITRE_3, m = { 0xC14E510A }, points = { { -2251, -1675, 5 } } },
        { id = "a_rita05", icone = "rencontre", apres = CHAPITRE_3, m = { 0xDFDFE85F }, points = { { -50, -1695, 5 } } },
        { id = "a_rita06", icone = "patte", heures = { 20, 6 }, points = { { -2271, 415, 2 }, { -311, 1737, 2 }, { -1390, 769, 5 }, { -535, 1119, 2 } } },
        { id = "a_rita07", icone = "rencontre", apres = CHAPITRE_3, m = { 0xE6001B17 }, points = { { 1570, -349, 5 } } },
    },
}

M.textes = {
    fr = {
        wendell = {
            wend01 = "Des poils sur les clôtures. Une odeur à faire pleurer un raton laveur. Et quelqu'un colle des affiches, dans le secteur. On ne colle pas d'affiches pour un simple chien. Et ça ne sort que la nuit.",
            wend02 = "Des petits carrés noirs et blancs poussent sur les murs. Tout le monde passe devant sans les voir. C'est bien ça, le problème.",
            wend03 = "J'ai capté un voisin sur les ondes. Il compte ses boîtes de conserve à voix haute. Un type aussi prêt sait forcément quelque chose.",
            wend04 = "Trois auditeurs, trois nuits, la même lumière, toujours après deux heures du matin. Et des voitures vides au bord de la route. Les clés sont encore dessus. Les gens, non. Ils étaient seuls. Et ça n'arrive pas toutes les nuits.",
            ["fin:wend04"] = "Alors c'est vrai. N'en parle à personne. Et ne crois pas que c'est fini : ceux qui y étaient en rêvent, certaines nuits. Va dormir. Et regarde bien ce qu'on te montre.",
            wend05 = "Il y a une maison que les chats contournent. Entre minuit et quatre heures, mon signal y fait des ronds. Je n'y suis pas entré. Je suis curieux, pas idiot.",
            wend06 = "Des gens très souriants se sont installés dans les parages. Trop souriants. Ils m'ont dit que j'avais une belle couleur. Je portais du gris.",
            wend07 = "Du béton, livré la nuit, pendant des années. Et aucun immeuble au bout. Quelqu'un, par ici, a gardé les comptes. Il attend juste qu'on lui parle. Le jour, seulement. La nuit, il ne sort plus.",
            wend08 = "Des gens viennent en vacances et ne rendent jamais leur chambre. Regarde les murs plutôt que la mer. Les visages y restent plus longtemps.",
        },
        rita = {
            rita01 = "Un gamin est passé avec un tas de papiers sous le bras. Une histoire de campagne. Il a rougi jusqu'aux oreilles, et on ne rougit pas comme ça pour des légumes.",
            rita02 = "Un client est revenu avec un sourire immense et une seule chaussure. Il parle encore d'une couleur. Mais il en parle à ma plante verte.",
            rita03 = "Deux messieurs, coupe bien courte, gros pourboire. Ils préparaient une petite fête. J'ai demandé si je pouvais venir. Ils ont fini leurs verres d'un coup.",
            rita04 = "Des jeunes avec des pancartes m'ont vidé la machine à café. Ils voulaient faire sortir quelqu'un de quelque part. J'ai pensé à mon ex, mais non.",
            rita05 = "Encore des pancartes, mais côté mer. Elles chantent faux, et elles ont l'air très décidées. Il paraît qu'il leur manque des bras. Et un peu de bon sens.",
            rita06 = "Tu vas dire que j'ai forcé sur la bouteille. On a vu passer une drôle de bête, dans le quartier, après neuf heures du soir. Debout. Avec des opinions.",
            rita07 = "Un vieux beau me raconte ses exploits depuis vingt ans. Il boite des deux jambes. Il dit qu'il lui en reste un dernier, et il cherche un public. Ou une ambulance.",
        },
    },
    en = {
        wendell = {
            wend01 = "Fur on the fences. A smell that would make a raccoon cry. And somebody's putting up flyers in the area. Nobody puts up flyers for a regular dog. And it only comes out at night.",
            wend02 = "Little black and white squares keep growing on the walls. Everybody walks right past them. That's exactly the problem.",
            wend03 = "I picked up a neighbor on the airwaves. He counts his canned food out loud. A man that ready has to know something.",
            wend04 = "Three listeners, three nights, the same light, always after two in the morning. And empty cars on the side of the road. The keys are still in them. The people aren't. They were alone. And it doesn't happen every night.",
            ["fin:wend04"] = "So it's true. Tell no one. And don't think it's over: the ones who were there dream about it, some nights. Go to sleep. And look closely at what they show you.",
            wend05 = "There's a house that cats walk around. Between midnight and four, my signal goes in circles there. I didn't go in. I'm curious, not stupid.",
            wend06 = "Some very smiley people have set up around here. Too smiley. They told me I had a beautiful color. I was wearing gray.",
            wend07 = "Concrete, delivered at night, for years. And no building at the end of it. Somebody around here kept the books. He's just waiting for someone to talk to him. Daytime only. He doesn't go out at night anymore.",
            wend08 = "People come here on vacation and never check out. Watch the walls, not the ocean. Faces stay up there longer.",
        },
        rita = {
            rita01 = "Some kid came by with a pile of papers under his arm. Something about the countryside. He blushed up to his ears, and nobody blushes like that over vegetables.",
            rita02 = "A customer came back with a huge smile and only one shoe. He's still talking about a color. But he's telling it to my potted plant.",
            rita03 = "Two gentlemen, very short haircuts, big tip. They were planning a little party. I asked if I could come. They finished their drinks in one go.",
            rita04 = "Some kids with signs drank my coffee machine dry. They wanted to get somebody out of somewhere. I thought of my ex, but no.",
            rita05 = "More signs, but by the water this time. They can't sing, and they look very determined. I hear they're short on hands. And a little short on common sense.",
            rita06 = "You're going to say I've been at the bottle. A strange animal was seen in the neighborhood, after nine at night. Standing up. With opinions.",
            rita07 = "An old charmer has been telling me about his exploits for twenty years. He limps on both legs. He says he's got one left in him, and he needs an audience. Or an ambulance.",
        },
    },
    es = {
        wendell = {
            wend01 = "Pelos en las vallas. Un olor que haría llorar a un mapache. Y alguien está pegando carteles por la zona. Nadie pega carteles por un simple perro. Y solo sale de noche.",
            wend02 = "Unos cuadraditos blancos y negros crecen en las paredes. Todo el mundo pasa por delante sin verlos. Ese es justo el problema.",
            wend03 = "He captado a un vecino en las ondas. Cuenta sus latas de conserva en voz alta. Un tipo tan preparado tiene que saber algo.",
            wend04 = "Tres oyentes, tres noches, la misma luz, siempre después de las dos de la madrugada. Y coches vacíos junto a la carretera. Las llaves siguen puestas. La gente, no. Iban solos. Y no pasa todas las noches.",
            ["fin:wend04"] = "Entonces es verdad. No se lo cuentes a nadie. Y no creas que se acabó: los que estuvieron allí sueñan con eso, algunas noches. Vete a dormir. Y fíjate bien en lo que te enseñan.",
            wend05 = "Hay una casa que los gatos rodean. Entre las doce de la noche y las cuatro, mi señal da vueltas allí. No entré. Soy curioso, no idiota.",
            wend06 = "Una gente muy sonriente se ha instalado por los alrededores. Demasiado sonriente. Me dijeron que tenía un color precioso. Iba de gris.",
            wend07 = "Hormigón, entregado de noche, durante años. Y ningún edificio al final. Alguien por aquí guardó las cuentas. Solo espera que le hablen. Solo de día. De noche ya no sale.",
            wend08 = "Hay gente que viene de vacaciones y nunca deja la habitación. Mira las paredes, no el mar. Las caras duran más ahí.",
        },
        rita = {
            rita01 = "Pasó un chaval con un montón de papeles bajo el brazo. Algo del campo. Se puso rojo hasta las orejas, y nadie se pone así por unas verduras.",
            rita02 = "Un cliente volvió con una sonrisa enorme y un solo zapato. Sigue hablando de un color. Pero se lo cuenta a mi planta.",
            rita03 = "Dos señores, pelo muy corto, buena propina. Preparaban una fiestecita. Pregunté si podía ir. Se acabaron la copa de un trago.",
            rita04 = "Unos jóvenes con pancartas me vaciaron la cafetera. Querían sacar a alguien de algún sitio. Pensé en mi ex, pero no.",
            rita05 = "Más pancartas, pero esta vez junto al mar. Cantan fatal y parecen muy decididas. Dicen que les faltan manos. Y un poco de sentido común.",
            rita06 = "Vas a decir que me pasé con la botella. Han visto un bicho raro por el barrio, después de las nueve de la noche. De pie. Con opiniones.",
            rita07 = "Un viejo galán me cuenta sus hazañas desde hace veinte años. Cojea de las dos piernas. Dice que le queda una, y busca público. O una ambulancia.",
        },
    },
}

-- precision, resserre (la petite zone), bloque (l'endroit exact), ailleurs (un autre endroit possible, si la rumeur en a plusieurs), plus_tard, erreur : ce que le contact repond. doute : il demande si c'est vrai avant de conclure. Le cercle est pose sur la carte au meme moment.
M.contacts = {
    rita = { id = "rita", nom = "Rita Calloway", langues = {
        fr = {
            type = "Rumeurs", role = "Patronne de bar",
            debuts = { "Tu ne sais pas la dernière ?", "Ça reste entre nous.", "Assieds-toi, il faut que je te raconte.", "J'en ai entendu une bonne, au comptoir.", "Moi, je ne répète jamais rien. Mais bon." },
            fins = { "C'est pas loin de toi, d'ailleurs.", "Je dis ça, je dis rien.", "Enfin, tu verras bien.", "Et tu ne tiens pas ça de moi.", "Si tu passes dans le coin, ouvre l'œil." },
            reactions = { "Je le savais ! Bon, raconte tout. Non, attends, je sers un client.", "Et moi qui croyais avoir tout entendu.", "Ça, je le garde pour moi. Jusqu'à ce soir.", "Tu m'offres la suite de l'histoire, je t'offre un verre.", "J'en étais sûre. Enfin, presque." },
            precision = { "Quelque part par là. J'ai déjà trop parlé.", "Regarde ta carte. En gros, hein, je tenais un plateau.", "On m'a dit « dans ce coin-là », avec un grand geste.", "C'est vague ? Mon client aussi était vague.", "Par là. Le reste, je le garde pour mes habitués.", "Je t'ai refait un rond. Pas très rond, le rond." },
            resserre = { "Bon, approche. C'est dans ce rond-là. Je n'ai rien dit.", "Tu me fais de la peine. Regarde ta carte.", "Allez, je resserre. Mais les yeux, c'est toi qui les ouvres.", "C'est tout près de ce point. Fais un tour, tu comprendras.", "Je t'ai mis l'endroit. À peu près. Je suis barmaid, pas GPS.", "Là. Et si on te demande, tu passais par hasard." },
            bloque = { "Tu as gagné, voilà l'endroit. Je perds mon mystère, moi.", "C'est là, pile là. Et tu me dois un pourboire.", "Je l'ai fait répéter deux fois à mon client. C'est là.", "Bon, le nez dessus. Je ne peux pas y aller à ta place.", "L'endroit exact, sur ta carte. Tu as perdu patience avant moi.", "Voilà. Même mon client le plus saoul trouverait." },
            ailleurs = { "Rien ? Alors ça a changé de trottoir. Essaie là.", "Un autre client m'a parlé d'un autre coin. Le voilà.", "Bon, il y a plusieurs versions de l'histoire. Va voir là.", "Ah zut. Regarde plutôt ici, on m'en a parlé aussi.", "Pas de chance. J'en ai une autre, d'adresse.", "C'était peut-être pas la bonne heure. Tente celle-ci." },
            plus_tard = { "Ok, ça va pas s'envoler. 👍", "👍", "Quand tu veux. Je bouge pas du comptoir.", "Ça marche. Une histoire, ça se garde.", "Ok 👌", "Pas de souci. J'en ai d'autres au chaud." },
            nouvelles = { "Alors, tu as des choses à me raconter ?", "Le comptoir s'impatiente. Du nouveau ?", "Je te garde un tabouret. Ça avance ?" },
            doute = { "Non ? Tu y étais, vraiment ?", "Tu l'as vu, toi ? Pour de vrai ?", "De tes yeux, vu ?" },
            erreur = { "Ah, tu vois. Moi aussi je raconte parfois trop vite.", "Pas grave, je n'avais encore rien répété. Enfin, presque.", "Bon. L'histoire tient toujours, alors.", "Et moi qui avais déjà prévenu tout le comptoir." },
        },
        en = {
            type = "Rumors", role = "Bar owner",
            debuts = { "You haven't heard the latest?", "This stays between us.", "Sit down, I have to tell you something.", "I heard a good one at the bar.", "I never repeat anything. But still." },
            fins = { "It's not far from you, by the way.", "I'm just saying.", "Anyway, you'll see.", "And you didn't hear it from me.", "If you're passing by, keep your eyes open." },
            reactions = { "I knew it! Okay, tell me everything. No, wait, I've got a customer.", "And here I thought I'd heard it all.", "I'm keeping that one to myself. Until tonight.", "You give me the rest of the story, I'll give you a drink.", "I was sure of it. Well, almost." },
            precision = { "Somewhere over there. I've said too much already.", "Check your map. Roughly, okay, I was carrying a tray.", "They told me \"around there\", with a big wave.", "Too vague? So was my customer.", "That way. The rest is for my regulars.", "I drew you another circle. It's not a very round circle." },
            resserre = { "Okay, come closer. It's in that circle. I said nothing.", "You're breaking my heart. Look at your map.", "Fine, I'll narrow it down. But you use your own eyes.", "It's right around there. Take a walk, you'll get it.", "I marked the spot. More or less. I tend bar, I'm not a GPS.", "There. And if anyone asks, you were just passing by." },
            bloque = { "You win, there's the spot. There goes my mystery.", "It's there, right there. And you owe me a tip.", "I made my customer say it twice. That's the place.", "There, right under your nose. I can't go there for you.", "The exact spot, on your map. You ran out of patience before I did.", "There you go. Even my drunkest customer would find it." },
            ailleurs = { "Nothing? Then it moved down the street. Try there.", "Another customer told me about another spot. Here it is.", "Okay, there's more than one version of the story. Go look there.", "Oh, shoot. Look here instead, I heard about this one too.", "Tough luck. I've got another address.", "Bad timing, maybe. Try this one." },
            plus_tard = { "Ok, it won't fly away. 👍", "👍", "Whenever you want. I'm not leaving this counter.", "Sure. A good story keeps.", "Ok 👌", "No problem. I've got others keeping warm." },
            nouvelles = { "So, got anything to tell me?", "The bar's getting impatient. Any news?", "Saving you a stool. How's it going?" },
            doute = { "No way. You were there, really?", "You saw it yourself?", "For real? With your own eyes?" },
            erreur = { "See, I get ahead of myself sometimes too.", "No harm done, I hadn't told anyone yet. Well, almost.", "All right. The story still stands, then.", "And I'd already told the whole bar." },
        },
        es = {
            type = "Rumores", role = "Dueña de un bar",
            debuts = { "¿No sabes la última?", "Esto queda entre nosotros.", "Siéntate, que tengo que contarte algo.", "He oído una buena en la barra.", "Yo nunca repito nada. Pero bueno." },
            fins = { "No queda lejos de ti, por cierto.", "Yo solo lo digo.", "En fin, ya verás.", "Y tú no lo has oído de mí.", "Si pasas por la zona, abre bien los ojos." },
            reactions = { "¡Lo sabía! Venga, cuéntamelo todo. No, espera, tengo un cliente.", "Y yo que creía haberlo oído todo.", "Esto me lo guardo para mí. Hasta esta noche.", "Tú me cuentas el resto y yo te invito a una copa.", "Estaba segura. Bueno, casi." },
            precision = { "En algún sitio por ahí. Ya he hablado demasiado.", "Mira tu mapa. Más o menos, ¿eh?, llevaba una bandeja.", "Me dijeron «por esa zona», con un gran gesto.", "¿Es vago? Mi cliente también lo era.", "Por ahí. El resto es para mis habituales.", "Te hice otro círculo. No muy redondo, el círculo." },
            resserre = { "Venga, acércate. Está en ese círculo. Yo no he dicho nada.", "Me das pena. Mira tu mapa.", "Vale, lo reduzco. Pero los ojos los pones tú.", "Está cerquísima de ahí. Date una vuelta y lo entenderás.", "Te marqué el sitio. Más o menos. Sirvo copas, no soy un GPS.", "Ahí. Y si preguntan, pasabas por casualidad." },
            bloque = { "Tú ganas, ahí tienes el sitio. Adiós a mi misterio.", "Es ahí, justo ahí. Y me debes una propina.", "Se lo hice repetir dos veces a mi cliente. Es ahí.", "Ahí, delante de tus narices. No puedo ir por ti.", "El sitio exacto, en tu mapa. Perdiste la paciencia antes que yo.", "Ya está. Hasta mi cliente más borracho lo encontraría." },
            ailleurs = { "¿Nada? Entonces se ha mudado de acera. Prueba ahí.", "Otro cliente me habló de otro sitio. Aquí lo tienes.", "Bueno, hay varias versiones de la historia. Mira ahí.", "Vaya. Mira mejor aquí, también me lo contaron.", "Mala suerte. Tengo otra dirección.", "Quizá no era buena hora. Prueba con esta." },
            plus_tard = { "Ok, no se va a escapar. 👍", "👍", "Cuando quieras. No me muevo de la barra.", "Vale. Una buena historia se conserva.", "Ok 👌", "Sin problema. Tengo otras guardadas." },
            nouvelles = { "¿Y? ¿Tienes algo que contarme?", "La barra se impacienta. ¿Novedades?", "Te guardo un taburete. ¿Cómo va?" },
            doute = { "¿No me digas? ¿Estuviste ahí, de verdad?", "¿Lo viste tú, en persona?", "¿En serio? ¿Con tus propios ojos?" },
            erreur = { "Ya ves, yo también hablo antes de tiempo.", "No pasa nada, aún no lo había contado. Bueno, casi.", "Está bien. La historia sigue en pie, entonces.", "Y yo que ya había avisado a toda la barra." },
        },
    } },
    wendell = { id = "wendell", nom = "Wendell Pike", langues = {
        fr = {
            type = "Ondes étranges", role = "Radio pirate",
            debuts = { "Personne ne lit derrière toi ? Bien.", "Ici Wendell. Ne réponds pas trop vite.", "Je ne devrais pas écrire ça ici.", "Coupe la radio. Non, pas la mienne.", "Coïncidence ? Il n'y en a jamais eu." },
            fins = { "Regarde autour de toi.", "Efface ce message.", "Je n'en dirai pas plus. Ils lisent.", "Tu es plus près que tu ne crois.", "Ouvre l'œil. Les deux, tant qu'à faire." },
            reactions = { "Je le savais. JE LE SAVAIS. Bon, efface tout.", "Et on me traite de fou. Merci.", "Tu l'as vu aussi, alors. On est deux, maintenant.", "J'en parle ce soir à l'antenne. Sans ton nom. Enfin, presque.", "Ça confirme ma théorie. Ça les confirme toutes." },
            precision = { "Le signal vient de cette zone. Je n'écrirai pas l'adresse.", "J'ai croisé trois cartes et un pendule. C'est par là.", "Regarde ta carte, puis oublie que je te l'ai dit.", "J'ai réduit le cercle. Pas trop, au cas où ils te suivent.", "Mon antenne frémit dans cette direction.", "Quelque part là-dedans. Je dois changer de fréquence." },
            resserre = { "Bon. Le signal est au plus fort ici. Je raccroche.", "Je prends un risque énorme. Regarde ta carte.", "C'est autour de ce point. Ne cours pas, ça attire l'attention.", "Tout converge là. Moi, je n'y mets pas les pieds.", "J'ai resserré. Fais semblant de te promener.", "Là. La suite, il faut la voir pour y croire." },
            bloque = { "Les coordonnées exactes. Brûle ton téléphone après.", "C'est ce point. Pas à côté. Ce point.", "J'ai tout recalculé trois fois. C'est exactement là.", "D'accord, je dis tout. S'il m'arrive quelque chose, tu sais pourquoi.", "Position confirmée. Moi, je débranche tout.", "Le point est sur ta carte. Je nierai l'avoir posé." },
            ailleurs = { "Rien ? Ils ont nettoyé. J'ai un autre point.", "C'est ce qu'ils veulent te faire croire. Va voir là.", "Tu as bien regardé les murs ? Si oui, il y a celui-ci.", "J'ai une liste. Voilà le suivant.", "Le signal s'est déplacé. Nouvelle position sur ta carte.", "Ils sont rapides. Essaie celui-là avant eux." },
            plus_tard = { "Ok. Ils attendront aussi.", "👍", "Reçu. Je reste à l'écoute.", "Ok. Mais ne tarde pas trop. Enfin, je dis ça.", "Compris. Terminé. 📻", "Bien. La patience, ils ne s'y attendent pas." },
            nouvelles = { "Au rapport. Tout va bien ?", "Je n'entends plus rien sur ta fréquence. Du nouveau ?", "Réponds si tu me reçois. Tu en es où ?" },
            doute = { "Vu de tes yeux ? Confirme.", "À cent pour cent ? Réponds vite.", "C'est bien toi qui l'as vu ? En personne ?" },
            erreur = { "Ils t'ont fait croire que c'était fini. Classique.", "Je n'ai rien noté. Rien d'officiel.", "Reçu. On reste sur l'affaire.", "Je le savais. C'était trop simple." },
        },
        en = {
            type = "Strange signals", role = "Pirate radio",
            debuts = { "Are you alone? Good.", "Wendell here. Don't answer too fast.", "I shouldn't be writing this here.", "Turn off the radio. No, not mine.", "Coincidence? There's never been one." },
            fins = { "Look around you.", "Delete this message.", "That's all I'll say. They read these.", "You're closer than you think.", "Keep an eye open. Both, while you're at it." },
            reactions = { "I knew it. I KNEW IT. Okay, delete everything.", "And they call me crazy. Thank you.", "So you saw it too. That makes two of us.", "I'm talking about it on air tonight. Without your name. Well, almost.", "That confirms my theory. That confirms all of them." },
            precision = { "The signal comes from that area. I won't write the address.", "I crossed three maps and a pendulum. It's over there.", "Look at your map, then forget I told you.", "I made the circle smaller. Not too small, in case they're following you.", "My antenna shivers in that direction.", "Somewhere in there. I have to change frequency." },
            resserre = { "Fine. The signal peaks right here. I'm hanging up.", "I'm taking a huge risk. Look at your map.", "It's around that spot. Don't run, it draws attention.", "Everything points there. Me, I'm not setting foot in it.", "I narrowed it down. Act like you're out for a walk.", "There. The rest, you have to see to believe." },
            bloque = { "Exact coordinates. Burn your phone afterwards.", "It's that spot. Not next to it. That spot.", "I ran the numbers three times. It's exactly there.", "All right, I'm telling you everything. If something happens to me, you know why.", "Position confirmed. I'm unplugging everything.", "The spot is on your map. I'll deny I put it there." },
            ailleurs = { "Nothing? They cleaned it up. I have another spot.", "That's what they want you to think. Go look there.", "Did you check the walls? If you did, there's this one.", "I keep a list. Here's the next one.", "The signal moved. New position on your map.", "They're fast. Get to this one before they do." },
            plus_tard = { "Ok. They'll wait too.", "👍", "Copy that. I'm still listening.", "Ok. But don't take too long. I'm just saying.", "Understood. Over and out. 📻", "Good. Patience, they won't see that coming." },
            nouvelles = { "Report in. Everything okay?", "Your frequency's gone quiet. Any news?", "Answer if you read me. Where are you at?" },
            doute = { "Seen with your own eyes? Confirm.", "A hundred percent? Answer fast.", "You saw it yourself? In person?" },
            erreur = { "They made you think it was over. Classic.", "I didn't write anything down. Nothing official.", "Copy that. We stay on it.", "I knew it. That was too simple." },
        },
        es = {
            type = "Ondas extrañas", role = "Radio pirata",
            debuts = { "¿Hay alguien contigo? Bien.", "Aquí Wendell. No contestes muy rápido.", "No debería escribir esto aquí.", "Apaga la radio. No, la mía no.", "¿Casualidad? Nunca ha habido ninguna." },
            fins = { "Mira a tu alrededor.", "Borra este mensaje.", "No diré más. Ellos leen esto.", "Estás más cerca de lo que crees.", "Abre un ojo. Los dos, ya que estamos." },
            reactions = { "Lo sabía. LO SABÍA. Bueno, bórralo todo.", "Y luego el loco soy yo. Gracias.", "Entonces tú también lo viste. Ya somos dos.", "Esta noche lo cuento en antena. Sin tu nombre. Bueno, casi.", "Eso confirma mi teoría. Las confirma todas." },
            precision = { "La señal viene de esa zona. No escribiré la dirección.", "He cruzado tres mapas y un péndulo. Es por ahí.", "Mira tu mapa y luego olvida que te lo dije.", "He reducido el círculo. No demasiado, por si te siguen.", "Mi antena tiembla en esa dirección.", "En algún sitio de ahí. Tengo que cambiar de frecuencia." },
            resserre = { "Vale. La señal es más fuerte aquí. Cuelgo.", "Estoy corriendo un riesgo enorme. Mira tu mapa.", "Está alrededor de ese punto. No corras, llama la atención.", "Todo apunta ahí. Yo no pienso ir.", "Lo he reducido. Haz como que paseas.", "Ahí. Lo demás hay que verlo para creerlo." },
            bloque = { "Las coordenadas exactas. Luego quema el teléfono.", "Es ese punto. No al lado. Ese punto.", "Lo he calculado todo tres veces. Es exactamente ahí.", "De acuerdo, lo cuento todo. Si me pasa algo, ya sabes por qué.", "Posición confirmada. Yo lo desenchufo todo.", "El punto está en tu mapa. Negaré haberlo puesto." },
            ailleurs = { "¿Nada? Lo han limpiado. Tengo otro punto.", "Eso es lo que quieren que creas. Mira ahí.", "¿Miraste bien las paredes? Si es así, está este otro.", "Tengo una lista. Aquí va el siguiente.", "La señal se ha movido. Nueva posición en tu mapa.", "Son rápidos. Llega a este antes que ellos." },
            plus_tard = { "Ok. Ellos también esperarán.", "👍", "Recibido. Sigo a la escucha.", "Ok. Pero no tardes mucho. Yo solo lo digo.", "Entendido. Corto. 📻", "Bien. Paciencia, eso no se lo esperan." },
            nouvelles = { "Informe. ¿Todo bien?", "No oigo nada en tu frecuencia. ¿Novedades?", "Responde si me recibes. ¿Cómo vas?" },
            doute = { "¿Visto con tus propios ojos? Confirma.", "¿Al cien por cien? Responde rápido.", "¿Lo viste tú? ¿En persona?" },
            erreur = { "Te hicieron creer que se había acabado. Típico.", "No anoté nada. Nada oficial.", "Recibido. Seguimos en el caso.", "Lo sabía. Era demasiado simple." },
        },
    } },
}

local textes = Rumeurs.repartir(Lieux)
for genre, liste in Lieux do
    for _, p in liste do
        p.apres = THEMES[p.theme]
    end
    M.pistes[genre], M.contacts[genre] = liste, Rumeurs.contacts[genre]
    for langue in M.textes do
        M.textes[langue][genre] = textes[langue][genre]
    end
end

return M

--[[ Licence des lieux de depart (Side Mission Markers)

MIT License

Copyright (c) 2026 Peron4TheWin

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
