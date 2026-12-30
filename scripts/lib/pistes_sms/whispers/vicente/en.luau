-- Vicente Arroyo, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Reading", role = "Retired proofreader",
        debuts = { "Good afternoon, it's Vicente.", "I have something for your bookshelf.", "I just found an old note of mine.", "Here's an address, if my notes are current.", "Do you have a moment?" },
        fins = { "Enjoy the read.", "Please don't fold the pages.", "Let me know if you spot a typo.", "I'll let you look.", "V. Arroyo" },
        reactions = { "Very good. I'm crossing it off my list (neatly, with a ruler).", "Perfect. Read the fine print too.", "Good news. I was sure of the address, but one always wonders.", "Thank you for telling me. Not many people do.", "Excellent. Let me know what you think of it.", "That's a day well spent." },
    },
    voix = {
        tics = { "I found a mistake on a cereal box. I wrote to the company.", "My red pencil is worn down. Sharpening another one.", "The mail came. Three flyers, eleven errors.", "One moment, I'm looking for my glasses. They're on my nose.", "I'm rereading this text one last time before I send it.", "Today's paper has two page 7s." },
        encore = { "You read more than my entire old newsroom.", "You're going to need a shelf.", "I've started a file with your name on it.", "Another good find. I never get tired of it.", "You're very consistent. I like that.", "At this rate you'll be recommending things to me." },
        lot = { "I have several titles, in the order I wrote them down.", "Here's a short list. I've proofread it.", "You'll want a pen for this.", "I organized my index cards. There were more than I thought." },
        epuise = { "I have nothing else to report.", "My index cards are empty for now.", "Nothing new. I'm rereading old issues.", "You have everything. I need to make a new list." },
    },
    jason = {
        magazines = { "Found it. I mostly look at the pictures.", "Read it.", "Found it. There's coffee stains on it.", "Got my hands on it.", "You were right about the place.", "Read it standing up, right there.", "Found it. Skipped the ads.", "OK, got it. Right where you said." },
        bd = { "Read the comic. Used to read those as a kid.", "Found it. The art's good.", "Got it. Lucia wants it after me.", "Got it. Read it real quick in the car.", "Found it. Didn't understand the story at all.", "Got it. Corner's torn off one page.", "OK, read it. The bad guy's pretty good.", "Found it. Brought back some stuff." },
        livres = { "Found the box. Took the book.", "Got it. Ain't started it yet.", "Found it. Good idea, those boxes.", "Got the book. It's a thick one.", "OK, found it. I'll read it on the dock.", "Got it. Read the back so far.", "Found it. Do I have to bring it back?", "Went by there. I have the book." },
    },
    lucia = {
        magazines = { "Found it! I'm reading it at the table. Jason hates that.", "Got it. Me and Jason are fighting over it.", "Read it, and I folded a page. Sorry, Vicente.", "I read it out loud to Jason. He was asleep.", "Found it! I'm keeping the cover.", "Found it. I felt like somebody was watching me.", "Got it! I feel so educated.", "OK, I got it. There were some big words." },
        bd = { "I love it! Are there more?", "Read it in ten minutes. I literally died.", "Found it! I did all the voices.", "I was not ready for that ending.", "Got it! I'm the hero, obviously.", "Found it. I read it over Jason's shoulder.", "The drawings are so good. Thank you, Vicente.", "Read it. I need the next one, now." },
        livres = { "I found the box, it's adorable!", "Got the book. It has less pages than I wanted.", "Found it! I read the ending first.", "Got it. I'm gonna read it in the bathtub.", "Those little boxes are so cute.", "Got the book! Three chapters already.", "Found it. A neighbor told me the whole story.", "Got it. I cried on page 30, thanks a lot." },
    },
    au_revoir = {
        ecrira = { "I'll write when I have another title.", "I have to go. I'm in the middle of an article.", "Goodbye for now. Back to my index cards." },
        dispo = { "Write anytime. I answer with full punctuation.", "I'm at home with a stack of newspapers.", "Have a good day." },
    },
    presente = {
        "Allow me to introduce myself: Vicente Arroyo, retired newspaper proofreader. I keep a long reading list (with addresses). Unfortunately, I told these businesses about the mistakes on their signs, and they no longer let me in.\nWould you go in my place?",
    },
    echanges = {
        rire = { "I laughed. Alone, in my kitchen.", "I'm writing that one down.", "That's funny, and it's a well-built sentence." },
        emu = { "That's a lovely message. I'm keeping it.", "That's very kind of you.", "I can't find anything to correct in that. Thank you." },
        choc = { "Sit down for a minute and drink something.", "It's only ink. Don't worry.", "It did the same thing to me the first time." },
        fier = { "A sentence like that needs no correcting.", "I'll give you that one gladly.", "Good. I'm making a note in the margin." },
    },
    tons = {
        fier = { "I feel so educated", "I'm the hero" },
        emu = { "Brought back some stuff", "Thank you, Vicente", "it's adorable", "Good idea, those boxes", "boxes are so cute" },
        choc = { "not ready for that ending", "I cried on page 30" },
        rire = { "He was asleep", "Didn't understand the story", "Jason hates that", "all the voices", "read the ending first" },
    },
}
