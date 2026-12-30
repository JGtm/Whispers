local LECTURE = { 0xF00DFD81, 0x8C65C9C9, 0x0CD96798, 0xB4E7CCCF, 0xFA0E6F9A, 0xB04BDC3A }
return { id = "vicente", nom = "Vicente Arroyo", regles = { vous = true, sujets = {
    magazines = { icone = "lecture", compteurs = LECTURE },
    bd = { icone = "lecture", compteurs = LECTURE },
    livres = { icone = "lecture", compteurs = LECTURE, sur_place = true },
} } }
