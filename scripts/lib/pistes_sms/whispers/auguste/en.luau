-- Auguste Pell, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Valuables", role = "Auctioneer",
        debuts = { "Forgive me for bothering you.", "I have a piece to bring to your attention.", "I was leafing through an old catalog.", "This one was confirmed to me last night.", "Do sit down, if you aren't already." },
        fins = { "Handle it with gloves.", "I'm counting on you to be careful.", "Tell me what condition it's in.", "Not a word to my colleagues.", "There's no rush, but don't wait too long." },
        reactions = { "Sold.", "Congratulations, that's a lovely find.", "I'm delighted. It's going in the ledger.", "You've spared me a sleepless night.", "Very good. Keep it somewhere safe.", "Someone else would have damaged it. Thank you." },
    },
    voix = {
        tics = { "I'm mending my scarf, so pardon the typos.", "They took my license, not my taste.", "The tea in this hotel is a disgrace.", "A man just walked in wearing a tie with ducks on it.", "My phone keeps changing \"gavel\" to \"gravel\".", "I had to sell my armchair. I'm writing this standing up." },
        encore = { "Your collection is starting to look respectable.", "I've known museums with less in them.", "You have a steady hand.", "I ought to put together a catalog for you.", "They don't teach that in school, you know.", "Few of my old clients had your patience." },
        lot = { "I have several pieces to show you.", "Here's enough to fill a display case.", "I'm giving you the whole page. So much for holding back.", "Bidding is open. Start wherever you like." },
        epuise = { "My notebook is empty, I'm sorry to say.", "I have nothing worthy of you today.", "The market is very quiet at the moment.", "I need a few days to call on some old contacts." },
    },
    jason = {
        cartes = { "Got the card.", "Found it. Not a crease on it.", "Got it in my pocket. Flat, I promise.", "Got it. This thing's really worth something?", "Found it. Pretty nice for a piece of cardboard.", "Took it. I had these as a kid.", "OK, one more.", "Got it. Nobody was watching it." },
        montres = { "Got the watch.", "Found it. Still runs.", "Got it. Not wearing it, I'd scratch it.", "Got it on my wrist.", "Got it. Damn thing's heavy.", "Found it. It's ten minutes fast.", "Took it. Good tip, Auguste.", "OK, got it. It's pretty shiny." },
    },
    lucia = {
        cartes = { "Got it! It's so sparkly.", "Found it. It's in my bra, safest place there is.", "One more card. Jason wants to trade. In his dreams.", "Got it. I blew the dust off and everything.", "Found it! I'm getting hooked and it's your fault.", "It's here, it's gorgeous and it's mine.", "Got it. I barely shoved anybody.", "Found it. OK, there's a fingerprint. It's not mine." },
        montres = { "Oh, Auguste. It's to die for.", "It's on my wrist and it's staying there.", "Found it! Now I can be late in style.", "Got the watch. My mom's gonna lose it.", "Got it. Everybody's looking at my hand.", "Found it. Jason says it's too much. As if.", "It's mine. It was made for me anyway.", "Got it! I've been telling everyone what time it is." },
    },
    au_revoir = {
        ecrira = { "I'll write as soon as something turns up.", "I must go, I'm expected at an appraisal.", "Until next time. Soon, I hope." },
        dispo = { "I remain at your disposal.", "Write to me anytime, I hardly sleep.", "My regards to your better half." },
    },
    presente = {
        "Good evening, my name is Auguste Pell. I sold valuables for thirty years, until a judge asked me to stop. I'm still allowed to talk about them, so I'm looking for somebody to go and fetch them.",
    },
    echanges = {
        rire = { "You've made me spill my tea.", "That's very rude, and very funny.", "I'll be using that one at dinner." },
        emu = { "I'm touched. People rarely say that sort of thing to me.", "Thank you. I needed to hear that.", "I'm glad it's in your hands." },
        choc = { "My apologies, I should have warned you.", "Have a glass of water, it will pass.", "I've seen auctions get rowdier than that." },
        fier = { "I take my hat off to you, and gladly.", "You have style, I can't deny it.", "A little modesty, please. But well done." },
        surprise = {
            seule = { "I hadn't mentioned that one. You manage very well without me.", "Now that surprises me. Keep it flat, please.", "You have a good eye. I'm making a note of it." },
            zone = { "I hadn't mentioned that one. My other directions still stand.", "A lovely surprise. It isn't the piece I sent you after, though.", "You have a good eye. Do carry on with the other search." },
        },
    },
    tons = {
        fier = { "Everybody's looking at my hand", "It was made for me", "it's mine" },
        emu = { "Pretty nice", "I had these as a kid", "Good tip, Auguste", "It's to die for" },
        choc = { "I'm getting hooked" },
        rire = { "ten minutes fast", "in my bra", "late in style", "In his dreams", "there's a fingerprint", "barely shoved anybody" },
    },
}
