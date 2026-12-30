-- Emmett Frost, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Claims", role = "Insurance adjuster",
        debuts = { "Hello. I have a file.", "I just came from a site visit.", "This is not advice.", "I was rereading a policy this morning.", "Did I tell you about this one?" },
        fins = { "You didn't hear it from me.", "I won't be in the neighborhood.", "Wear gloves. It's chilly out.", "I'd read this message twice if I were you.", "Best regards." },
        reactions = { "Good. I'll be getting a phone call, then.", "I had a feeling.", "The client will be very surprised.", "Thank you. I'll get the form ready.", "Very good. I never saw this.", "Well, that's what the deductible is for." },
    },
    voix = {
        tics = { "I'm having coffee outside. Beautiful day.", "Excuse me, my pen is leaking.", "I have a client who claimed the same piano three times.", "I'm in meetings all morning.", "By the way, go read your renter's insurance.", "People write their codes on pieces of paper. All of them." },
        encore = { "I've rarely had this much work.", "The home office is asking what's going on in Leonida.", "My numbers are going to be interesting this year.", "You're very consistent. I appreciate that.", "Somebody's going to ask me about this eventually.", "I had to buy more binders." },
        lot = { "Several files came in at once.", "I'm passing along the whole stack.", "These are my site visits for the week.", "Take your time, there are a few." },
        epuise = { "I have no open files.", "Everybody seems well protected at the moment.", "Nothing this week. I'm taking Friday off.", "My desk is empty. It's rather nice." },
    },
    jason = {
        coffres = { "Safe's empty.", "It's open. Took two minutes.", "Done. Your info was good.", "Got the money.", "All good. I closed the door behind me.", "Handled. Your client's not too bright.", "Went by there. Nothing left.", "Open. I kept the change." },
        conteneurs = { "Container's open.", "Done. Those things are loud as hell.", "Emptied it. Plenty in there.", "Got it open. Good tip.", "Found it. Had to move some stuff.", "All good, it's loaded up.", "It's open. Now my back hurts.", "Done. Nobody asked me anything." },
    },
    lucia = {
        coffres = { "Safe's open! I have magic hands.", "It's empty, honey. Go ahead and send your form.", "Done. I left a little note, it's polite.", "Oh my god, all that money alone in the dark.", "Got it! And I did it in heels.", "Opened it. They didn't deserve that safe.", "I took it all. They're insured, right?", "There you go. You can be proud of me." },
        conteneurs = { "It's open! It's like a giant surprise egg.", "There were sparks everywhere, it was so pretty.", "Emptied it. Jason's carrying, I'm supervising.", "Done. It's all in my hair.", "Got it open and I put on movie music for it.", "I took everything, even the thing I can't identify.", "Found it! I got lost three times, but I found it.", "Done. Next time warn me about the dust." },
    },
    au_revoir = {
        ecrira = { "I'll write after my next visit.", "I have to go, a client is waiting.", "Talk soon. There's always another file." },
        dispo = { "You have my number.", "I answer during business hours, and usually after.", "Safe travels, both of you." },
    },
    presente = {
        "Emmett Frost, insurance. I inspect businesses and I write down what isn't locked properly. If I touch anything, I lose my license. You don't.",
    },
    echanges = {
        rire = { "I'm laughing, but quietly. I'm in a meeting.", "Very good. I can't put that in the report.", "You're a nice change from my clients." },
        emu = { "That's kind. People don't usually thank the adjuster.", "Thank you. I'll tell my wife, minus the details.", "I appreciate that, I really do." },
        choc = { "I've seen worse. A hot tub, on a fifth floor.", "Yes, people are remarkable.", "Breathe. Nobody got hurt, that's what matters." },
        fier = { "That's careful work, I'll admit.", "I couldn't have done it better. I wouldn't have done it at all, of course.", "You should see the other files." },
    },
    tons = {
        fier = { "magic hands", "in heels", "proud of me", "Took two minutes" },
        emu = { "Good tip", "it was so pretty", "left a little note" },
        choc = { "loud as hell", "got lost three times" },
        rire = { "kept the change", "They're insured", "I'm supervising", "in my hair", "my back hurts", "not too bright", "movie music", "can't identify" },
    },
}
