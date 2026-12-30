-- Ce qui lie un message au precedent, en anglais. Voir suites_fr.luau.
return require("pistes_sms/paquets").suites({
    accepte = {
        jason = { "I'll check it out.", "Okay, on my way.", "Sounds good, I'll stop by.", "I'm on it.", "Hang tight, I'll go see.", "Okay, I'll take a look and let you know." },
        lucia = { "On my way. You better be right.", "Okay, now I'm curious. Going.", "I'm already on my way.", "Fine, you got me, I'll go look.", "Going. If it sucks, you're gonna hear about it.", "Okay. I'll tell you after." },
    },
    jour = { "day", "Day", "too nice", "nap", "☀️" },
    salut = { motif = "Morning", de = 5, a = 12 },
    suite = { "Next?", "the next one", "send me another", "any more like that" },
    encore = { "I've got others, don't worry.", "More on the way, promise.", "I've got some left, I'll text you.", "You want more already! Soon." },
    tons = { -- voir suites_fr.luau
        fier = { "You're welcome", "Too easy", "that good", "Jason would've", "earned a drink", "first try", "on my wrist" },
        emu = { "gorgeous", "beautiful", "standing up", "pretty good.", "from up there" },
        choc = { "gonna believe me", "was weird", "don't wanna know" },
        rire = { "ridiculous", "Guess who", "Talked to myself", "That was fun", "watched me the whole", "pictures", "I swear" },
    },
    -- presente : premier message d'un contact, avant sa premiere piste ; enchante, mefiant : ce que le personnage repond.
    enchante = {
        jason = { "Okay, noted. Thanks.", "Got it. We'll keep an eye out.", "I'm saving your number.", "Sounds good. We'll see what we can do.", "Okay. Text whenever.", "No problem, we'll look into it." },
        lucia = { "Okay, I like you. Keeping your number.", "Finally, somebody interesting in my contacts.", "Noted. Jason's gonna act annoyed, ignore him.", "Good timing, I was dying of boredom.", "Saving your number. Don't make me regret it.", "We're nosy, both of us. Send me what you got." },
    },
    mefiant = {
        jason = { "Okay. Weird, but okay.", "Noted. I think.", "If you say so.", "We'll see. I'll hang on to your number." },
        lucia = { "No idea who you are, but keep going.", "This is so shady. I love it.", "Okay, this sounds like the start of a bad movie.", "No clue how you got this number. Anyway, I'm listening." },
    },
    surprise = { -- le joueur a pris une carte que le contact n'avait pas indiquee
        jason = { "Found a card. Not one you told me about.", "Stumbled on a card. Figured you'd wanna know.", "Just picked up a card. Had nothing to do with your tips.", "Got another card. Wasn't even looking." },
        lucia = { "Guess who just found a card with no help.", "Got a card, and I don't owe you a thing this time.", "I ran into a card. Just like that, walking by.", "A card! Didn't even need you for it." },
    },
    a_plus = { -- reponse a un au revoir
        jason = { "Later. Thanks again.", "Till next time.", "Sounds good, talk later.", "Okay, stay in touch.", "Later. Take care of yourself.", "You know where to find me." },
        lucia = { "Later. Save me the good ones.", "Okay, go. Talk soon.", "Till next time. You have my number, use it.", "Anytime, I get bored fast.", "Alright, later. Behave.", "Gotta go too, I'm in the middle of something." },
    },
    adieu = { -- le contact n'a plus rien du tout
        jason = { "It's been good. Thanks for everything.", "Thanks for everything. I mean it.", "We did good work, you and me.", "Okay. Take care of yourself.", "I'm gonna miss this, I think." },
        lucia = { "It's over already? Okay, I admit it, that was fun.", "We made a hell of a team. Don't tell anybody.", "I'm gonna miss you. A little. Don't get excited.", "Thanks for everything, seriously. Take care.", "If you think of another one, you better text me." },
    },
    -- Fin d'echange. ecrira : il promet d'ecrire, donc jamais avec la frequence "Sur demande". dispo : il reste joignable.
    au_revoir = {
    },
    presente = {
        dex = {
            "We don't know each other. I'm Dex. Well, let's say Dex.\nI used to drive for people. Now I listen. I'll let you know when a place deserves a visit.",
            "Dex Malloy, information of all kinds.\nI don't snitch, I share. Big difference. If anybody asks where you got this, you dreamed it. 🤫",
        },
        odette = {
            "Ah, there you are! Odette Quill, diver for forty years, talker since birth. 🌊\nI've seen some huge things! My knees can't keep up anymore, so I tell the story and you go look.",
            "It's Odette! The old lady with the diving mask, down at the dock.\nMy head is full of shipwrecks and wonders. They say I exaggerate. That's false, ten thousand times false! 😄",
        },
        rita = {
            "Hi, sweethearts! It's Rita, from the bar 🍸\nYou don't know me, but I've heard about you. Good things! Mostly good things.\nI'll tell you a story now and then. It stays here.",
            "Rita Calloway. The bar is mine. The gossip is my customers'.\nI keep everything to myself, except what I repeat. You're going to love me 😘",
        },
        wendell = {
            "This message doesn't exist.\nYou can call me Wendell. Or not. I broadcast at night, on a frequency they haven't found. 📻\nI'll tell you what I pick up.",
            "Don't ask how I got this number.\nWendell. Free radio. You listen, I talk, and nobody saw a thing.",
        },
    },
}, "en")
