return { id = "emmett", nom = "Emmett Frost", regles = { vous = true, couleur = "cuivre", sujets = {
    coffres = { icone = "coffre", fouille = true, sur_place = true },
    conteneurs = { icone = "conteneur", fouille = true, sur_place = true, apres = require("pistes_sms/astuces").etapes[3] }, -- ils s'ouvrent avec un outil du chapitre 3
} } }
