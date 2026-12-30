-- Ce qui lie un message au precedent, en espagnol. Voir suites_fr.luau.
return require("pistes_sms/paquets").suites({
    accepte = {
        jason = { "Voy a ver.", "OK, voy para allá.", "Está bien, paso a verlo.", "Yo me encargo.", "Espérame, voy a ver.", "OK, lo miro y te aviso." },
        lucia = { "Voy. Más te vale tener razón.", "OK, ahora tengo curiosidad. Voy.", "Ya estoy en el auto.", "Bueno, ganaste, voy a ver.", "Voy. Si es una tontería, me vas a oír.", "OK. Después te cuento." },
    },
    jour = { "día", "Día", "siesta", "☀️" },
    salut = { motif = "Buenos días", de = 5, a = 14 },
    suite = { "¿El siguiente?", "el siguiente", "repetimos", "¿Tienes más así?" },
    encore = { "Tengo más, no te preocupes.", "Ya llega la próxima, prometido.", "Me quedan algunas, te aviso.", "¡Ya quieres más! Pronto." },
    tons = { -- voir suites_fr.luau
        fier = { "De nada", "Fácil, la verdad", "demasiado fácil", "Jason habría", "gané un trago" },
        emu = {  },
        choc = {  },
        rire = { "ridículo", "Adivina quién", "Hablé sola", "Estuvo divertido", "me miró rebuscar" },
    },
    -- presente : premier message d'un contact, avant sa premiere piste ; enchante, mefiant : ce que le personnage repond.
    enchante = {
        jason = { "OK, anotado. Gracias.", "Recibido. Estaremos atentos.", "Guardo tu número.", "Está bien. Veremos qué podemos hacer.", "OK. Escribe cuando quieras.", "Sin problema, lo miraremos." },
        lucia = { "OK, me caes bien. Me quedo con tu número.", "Por fin alguien interesante en este teléfono.", "Anotado. Jason finge que se queja, no le hagas caso.", "Qué oportuno, me moría de aburrimiento.", "Guardo tu número. No hagas que me arrepienta.", "Somos curiosos y tenemos auto. Dale." },
    },
    mefiant = {
        jason = { "OK. Raro, pero OK.", "Anotado. Creo.", "Si tú lo dices.", "Ya veremos. Guardo tu número." },
        lucia = { "No sé quién eres, pero sigue.", "Esto es muy turbio. Me encanta.", "OK, parece el comienzo de una película mala.", "Yo no te di este número. En fin, te escucho." },
    },
    surprise = { -- le joueur a pris une carte que le contact n'avait pas indiquee
        jason = { "Encontré una carta. De esa no me habías hablado.", "Di con una carta de casualidad. Pensé que te interesaría.", "Tengo otra carta. Ni la estaba buscando." },
        lucia = { "Adivina quién acaba de encontrar una carta sin ayuda.", "Tengo una carta y esta vez no te debo nada.", "¡Una carta! Y ni siquiera te necesité." },
    },
    a_plus = { -- reponse a un au revoir
        jason = { "Hasta luego. Gracias otra vez.", "Hasta la próxima.", "Está bien, hablamos luego.", "OK, seguimos en contacto.", "Hasta luego. Cuídate.", "Ya sabes dónde encontrarme." },
        lucia = { "Hasta luego. Guárdame las mejores.", "OK, vete. Ya hablaremos.", "Hasta la próxima. Tienes mi número, úsalo.", "Cuando quieras, me aburro rápido.", "Bueno, hasta luego. Pórtate bien.", "Yo también me voy, Jason está tocando la bocina." },
    },
    adieu = { -- le contact n'a plus rien du tout
        jason = { "Fue un placer. Gracias por todo.", "Gracias por todo. De verdad.", "Hicimos un buen trabajo, los dos.", "OK. Cuídate mucho.", "Voy a extrañar esto, creo." },
        lucia = { "Ya se acabó. Bueno, lo admito, estuvo genial.", "Éramos un gran equipo. No se lo digas a nadie.", "Te voy a extrañar. Un poco. No te emociones.", "Gracias por todo, en serio. Cuídate.", "Si te acuerdas de otra, más te vale escribirme." },
    },
    -- Fin d'echange. ecrira : il promet d'ecrire, donc jamais avec la frequence "Sur demande". dispo : il reste joignable.
    au_revoir = {
    },
    presente = {
        dex = {
            "No nos conocemos. Soy Dex. Bueno, digamos Dex.\nAntes conducía para cierta gente. Ahora escucho. Les aviso cuando un sitio merezca una visita.",
            "Dex Malloy, información de todo tipo.\nYo no delato a nadie, yo comparto. Es distinto. Si les preguntan de dónde sale esto, lo soñaron. 🤫",
        },
        odette = {
            "¡Ah, aquí están! Odette Quill, buceadora durante cuarenta años, charlatana desde siempre. 🌊\n¡He visto cosas enormes! Mis rodillas ya no dan más, así que yo cuento y ustedes van a ver.",
            "¡Soy Odette! La vieja de las gafas de buceo, la del muelle.\nTengo la cabeza llena de naufragios y maravillas. Dicen que exagero. ¡Mentira, diez mil veces mentira! 😄",
        },
        rita = {
            "¡Hola, cariños! Soy Rita, la del bar 🍸\nNo me conocen, pero yo he oído hablar de ustedes. ¡Cosas buenas! Sobre todo buenas.\nLes contaré algo de vez en cuando. De aquí no sale.",
            "Rita Calloway. El bar es mío. Los chismes son de mis clientes.\nMe lo guardo todo, menos lo que repito. Me van a adorar 😘",
        },
        wendell = {
            "Este mensaje no existe.\nPueden llamarme Wendell. O no. Emito de noche, en una frecuencia que no han encontrado. 📻\nLes diré lo que capto.",
            "No pregunten cómo conseguí este número.\nWendell. Radio libre. Ustedes escuchan, yo hablo, y nadie ha visto nada.",
        },
    },
}, "es")
