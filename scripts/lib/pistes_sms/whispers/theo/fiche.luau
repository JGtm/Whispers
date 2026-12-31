local LECTURE = { 0xF00DFD81, 0x8C65C9C9, 0x0CD96798, 0xB4E7CCCF, 0xFA0E6F9A, 0xB04BDC3A }
return { id = "theo", nom = "Theo Monroe", regles = { couleur = "prune", sujets = {
    vetements = { icone = "maillot", couleur = "cuivre", sur_place = true },
    scans = { icone = "photo", compteurs = { 0x7095A553, 0x8251E323, 0x8ED74522, 0x96B35BDD, 0xEDA00091, 0x3C1FF692, 0xC8922BEB }, sur_place = true },
    tatouages = { icone = "photo", compteurs = LECTURE, sur_place = true },
    styles = { icone = "photo", compteurs = LECTURE, sur_place = true },
} } }
