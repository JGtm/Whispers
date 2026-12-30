-- Tamsin Rahimi, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Deliveries", role = "Scooter courier",
        debuts = { "real quick, got one", "between two drop-offs", "texting you from a red light", "ok this one's yours", "before I forget" },
        fins = { "no time, you go", "lemme know", "ok gotta run, food's getting cold", "watch yourself out there", "all yours" },
        reactions = { "cool, one less thing on my mind", "oh nice", "love that. I just got a 40 cent tip", "knew you'd go", "5 stars for you", "yesss. writing it down" },
    },
    voix = {
        tics = { "my scooter's making a weird noise", "guy says his fries are cold. he ordered sushi", "hang on, someone's honking at me", "another wrong gate code", "I have 11 minutes to cross the whole city", "eating in an elevator, don't judge" },
        encore = { "ok you've done a lot of these", "at this point you can have my job.", "at this rate I'm gonna need new rooftops", "you're faster than my app", "keep going, I see these every day", "honestly thought you'd quit by now" },
        lot = { "big day, sending you everything", "got a few, do them in any order", "ok that's my whole notes app", "all of this is from yesterday's route" },
        epuise = { "I'm out, gotta ride", "didn't see anything new today", "did nothing but offices this week, no luck", "nothing left. I'll look tonight" },
    },
    jason = {
        boites = { "Got the yellow box.", "Yep, emptied it.", "Found it. Took some doing.", "Done. My knees say hi.", "Got it. Wasn't much in there, but I'll take it.", "Yeah, it was there.", "Box is open. Next.", "Got it. You got good eyes, Tamsin." },
        colis = { "Picked it up.", "Got it. Didn't touch anything else.", "Found it, it's in the bag.", "Took what was there.", "Done. Nobody saw me.", "Got it. Right where you said.", "Alright, that's mine now.", "Picked it up. Weird place to leave that." },
        rencontres = { "Went by. You were right.", "Saw it. Don't know what to think.", "Yep, right there. This town's got everything.", "I was there. Didn't follow all of it.", "Yeah, I saw that.", "Saw it. Two minutes was plenty.", "Done. Strange spot you got there.", "Found it. We talked a little." },
    },
    lucia = {
        boites = { "Got it!! You're the best", "Opened it. I love these, it's like my birthday.", "OK I went. I broke a nail, you're paying for that.", "Got it! My hands are filthy, but I got it.", "Found it. Jason just watched, very helpful.", "Emptied it. Thanks babe.", "Hey, got it on the first try.", "OK I almost fell, but I got it." },
        colis = { "Aaand it's in my purse.", "Got it. Is it Christmas?", "Got it! Somebody's gonna cry about this.", "It's mine. Who do I thank?", "Found it in like two seconds, you gotta admit that's good.", "OK I took everything. Everything.", "Found it. My hands are sticky and I don't wanna know.", "It's mine now. I don't even feel bad." },
        rencontres = { "I went, I loved it.", "What did I just watch?", "Saw it! I filmed it, I'll show you.", "Oh my god, Tamsin. What a show.", "I stayed for an hour, thanks a lot.", "Found it. This city, I swear.", "I laughed the whole way home.", "Done! Got any more like that?" },
    },
    au_revoir = {
        ecrira = { "I'll text you if I see something", "ok, got an order. later", "I'll hit you up after my shift" },
        dispo = { "text me whenever, I answer at red lights", "I'm out till midnight anyway", "ok, later" },
    },
    presente = {
        "hey it's Tamsin, I deliver food on a scooter. I see yellow boxes everywhere but the app tracks me by gps, if I stop I lose the order. I send you the addresses and you keep whatever you find",
    },
    echanges = {
        rire = { "haha ok", "I'm dying, almost missed my turn", "stop, I'm driving" },
        emu = { "aw. that's really nice", "nobody ever says that, they just ask where the sauce is", "ok that made my day" },
        choc = { "oh wow ok", "and you haven't even met my customers", "welcome to my life" },
        fier = { "ok show-off", "fine, I'm impressed", "I'd tip you if I had any change" },
    },
    tons = {
        fier = { "on the first try", "admit that's good" },
        emu = { "You're the best", "I loved it", "Thanks babe", "good eyes" },
        choc = { "what to think", "What did I just watch", "Strange spot", "almost fell" },
        rire = { "My knees", "very helpful", "gonna cry", "laughed the whole way", "you're paying for that" },
    },
}
