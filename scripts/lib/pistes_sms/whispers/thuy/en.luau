-- Thuy Landry, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Swamp and sea", role = "Swamp guide",
        debuts = { "OK, sit down, this is a good one.", "Champion just reminded me.", "I was down at the dock with my cousin.", "I'll make it quick, I've got customers.", "Did you eat breakfast?" },
        fins = { "And wear sunscreen.", "Champion says hi.", "Take some water with you.", "Tell me if it's changed.", "Get back before dark." },
        reactions = { "Ha, I knew it! So did Champion.", "Good job. I'm going to tell everybody and double the numbers.", "Well, there you go! Wasn't so hard.", "I'm so happy. Really, I am.", "Ha! Tuesday's group looked for that for three hours.", "Wonderful. I'm putting an X on the map." },
    },
    voix = {
        tics = { "Champion ate a whole sandwich, wrapper too.", "I've got a tourist who wants to pet a gator. I'm explaining.", "There's a mosquito in the kitchen, give me two minutes.", "My cousin's calling. Not picking up.", "I lost a boot in the mud this morning.", "Champion's snoring so loud I can't hear myself type." },
        encore = { "You're going to end up taking my job.", "You're family now, Champion decided.", "I've got customers who've been coming for ten years and seen less.", "Keep that up and I'll give you a free hat.", "You know this place better than I do now.", "We're running out of room on my map." },
        lot = { "I've got a bunch, take your pick.", "Sending you everything before I forget.", "Pack a cooler, this'll take you all week.", "OK, it all came back to me at once. Here." },
        epuise = { "I'm out for now. Got to give nature a break.", "I've been all over, even Champion's looking.", "Nothing new. The water's too high.", "I'm all out. Let me ask around at the dock." },
    },
    jason = {
        chasse = { "Went out there. Sat a while, it was nice.", "Stopped by the spot you told me about.", "I was there. Saw some movement.", "Saw it. I went slow, like you said.", "I went. I've got mud up to here.", "Good spot, Thuy. I'll go back.", "Walked all around it. Nothing bit me.", "OK, I went. It's quiet out there." },
        peche = { "I went. It's a good spot.", "Threw a couple of casts. They're biting.", "I was there. Didn't think about anything, it was nice.", "Found the spot. Thanks, Thuy.", "Fished a little. I'm not telling you how big.", "Went by. Nobody around.", "Good place. I lost a lure.", "OK, I went. I smell like fish." },
        doublons = { "Got the doubloon.", "Found it. It beeped right away.", "Got it. There's water in my ears.", "A gold coin, yeah. Not bad.", "Got it. Dug everywhere else first.", "All good, it's in my pocket.", "Found it. This stuff pays.", "Got it. Almost ran out of air." },
        bouteilles = { "Got the bottle.", "Found it. I read the note.", "Got it. Handwriting's terrible.", "All right, bottle's open.", "Found it. Strange message.", "Got it. Made me think.", "Found it. There's really a paper in there.", "OK, I read it." },
        tresors = { "Brought the thing up.", "Found it, under the sand.", "Got it. Is this real?", "All good, got it up to the surface.", "Got it. It's been down there a long time.", "Found it. Thought it was a beer can.", "Got it. Thanks for the spot.", "OK, it's in the bag. I'm soaked." },
    },
    lucia = {
        chasse = { "I went! I stepped in something and I don't wanna know.", "I was there. I whispered for an hour.", "That place is so pretty. I hardly talked.", "Walked all around it. Tell Champion I wasn't scared.", "I went. Jason screamed before I did.", "Done! I have a leaf in my hair.", "Saw the place. Nature is nuts.", "I was there! The mosquitoes loved me." },
        peche = { "I went. Fishing takes a long time, huh?", "I cast the line! Behind me, but I cast it.", "Found the spot. Mostly I got a tan.", "I was there! I talked to the fish, they don't care.", "It's beautiful out there. Thank you, Thuy.", "I went with Jason. He didn't say a word, he was so happy.", "Found the place. My nails are ruined.", "OK, I get why you love this." },
        doublons = { "A doubloon! I'm a pirate!", "Got it! I bit it like they do in the movies.", "Found it. My hair's all seaweed but I'm rich.", "Got the coin! I want ten more.", "It's so shiny! Jason wants to hold it. No.", "Found it! That detector killed my ears.", "Got it, and I saw a turtle too.", "One gold coin for me. Thanks, ocean." },
        bouteilles = { "I got the bottle! I love it, it's like a movie.", "I read it. I got chills.", "Found it! I thought it was gonna be a love letter.", "I read the message to Jason, with the voice and everything.", "Got it. Who still does this?", "Found it. Now I wanna write one.", "The bottle's mine. So is the story.", "Found it! It's kinda sad, right?" },
        tresors = { "I found treasure. Real treasure, Thuy!", "Got it! I don't wanna sell it, it's too pretty.", "Brought it up! I screamed underwater, it doesn't work.", "It's mine, the museum can cry about it.", "Found it. I'm soaked, but I'm queen of the sea.", "Got it! Hundreds of years down there, and then me.", "Found it! There's a crab in my boot.", "Got it. Jason dropped it twice." },
    },
    au_revoir = {
        ecrira = { "I'll text you next time I take the boat out.", "OK, customers are here. Talk later.", "Gotta go, Champion fell in the water." },
        dispo = { "Text me whenever, I get signal at the end of the dock.", "Come see us, there's always coffee.", "All right, drive safe." },
    },
    presente = {
        "Hi! Thuy Landry, swamp guide, and Champion's the dog. I've got tourists on the boat all day, so I go right past animals and treasure and I can't stop. I tell you where, you tell me how it went, welcome to the team!",
    },
    echanges = {
        rire = { "Ha! I'm using that on the next group.", "Stop, I'm going to fall off the boat.", "Champion wagged his tail. He got it." },
        emu = { "Oh, that's sweet. I'll tell Champion you said that.", "You're going to make me cry in front of the customers.", "That's why I do this job, you know." },
        choc = { "It happens. Drink some water.", "My first time, I climbed on the roof of the boat.", "Just breathe. Champion's scared of everything too." },
        fier = { "Well, look at you! Good job, though.", "I'm telling everybody I taught you that.", "Go on, enjoy it. You earned it." },
    },
    tons = {
        fier = { "I'm a pirate", "I wasn't scared", "the museum can cry" },
        emu = { "Good spot, Thuy", "it was nice", "so pretty", "It's beautiful out there", "why you love this", "Real treasure, Thuy", "it's too pretty", "Thanks for the spot", "saw a turtle", "kinda sad" },
        choc = { "ran out of air", "I got chills" },
        rire = { "not telling you how big", "Behind me", "smell like fish", "Jason screamed before", "a crab in my boot", "they don't care", "a beer can", "queen of the sea", "with the voice and everything" },
    },
}
