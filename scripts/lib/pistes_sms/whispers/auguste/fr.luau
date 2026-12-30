-- Auguste Pell, voir paquets.luau. Le joueur est Jason ou Lucia : aucun accord ne doit choisir.
return {
    contact = {
        type = "Objets de valeur", role = "Commissaire-priseur",
        debuts = { "Permettez que je vous dérange.", "J'ai une pièce à vous signaler.", "Je feuilletais un ancien catalogue.", "Celle-ci m'a été confirmée hier soir.", "Asseyez-vous, si ce n'est pas déjà fait." },
        fins = { "Manipulez-la avec des gants.", "Je compte sur votre soin.", "Dites-moi dans quel état elle est.", "N'en parlez pas à un confrère.", "Rien ne presse, mais ne tardez pas." },
        reactions = { "Adjugé.", "Je vous félicite, c'est une belle prise.", "J'en suis ravi. Je l'inscris au registre.", "Vous m'épargnez une nuit d'inquiétude.", "Très bien. Rangez-la en lieu sûr.", "Quelqu'un d'autre l'aurait abîmée. Merci." },
    },
    voix = {
        tics = { "Je raccommode mon écharpe, pardonnez les fautes.", "On m'a radié, mais on ne m'a pas retiré le goût des belles choses.", "Le thé de cet hôtel est une honte.", "Un homme vient d'entrer avec une cravate à motifs de canards.", "Mon téléphone corrige « marteau » en « marathon ».", "J'ai dû vendre mon fauteuil. Je vous écris debout." },
        encore = { "Votre collection commence à avoir de l'allure.", "J'ai connu des musées moins bien fournis.", "Vous avez la main sûre.", "Je devrais vous préparer un catalogue.", "On n'apprend pas cela dans les écoles, vous savez.", "Peu de mes anciens clients auraient eu votre patience." },
        lot = { "J'ai plusieurs pièces à vous présenter.", "Voici de quoi remplir une vitrine.", "Je vous donne toute la page, tant pis pour ma réserve.", "La vente est ouverte, commencez par où vous voudrez." },
        epuise = { "Mon carnet est vide, je le regrette.", "Je n'ai rien qui soit digne de vous aujourd'hui.", "Le marché est très calme en ce moment.", "Il me faut quelques jours pour renouer des contacts." },
    },
    jason = {
        cartes = { "J'ai la carte.", "Trouvée. Elle est pas pliée.", "C'est bon, elle est dans ma poche. À plat, promis.", "Je l'ai. Ça vaut vraiment quelque chose ?", "Trouvée. C'est joli, pour un bout de carton.", "Je l'ai prise. J'avais les mêmes, gamin.", "Ok, une de plus.", "Je l'ai. Personne la surveillait." },
        montres = { "J'ai la montre.", "Trouvée. Elle marche encore.", "Je l'ai. Je la mets pas, je vais la rayer.", "C'est bon, je l'ai au poignet.", "Je l'ai. C'est lourd, ce machin.", "Trouvée. Elle avance de dix minutes.", "Je l'ai prise. Bon tuyau, Auguste.", "Ok, je l'ai. Ça brille pas mal." },
    },
    lucia = {
        cartes = { "Je l'ai ! Elle brille trop.", "Trouvée. Je la garde dans mon soutif, c'est l'endroit le plus sûr.", "Une carte de plus. Jason veut faire un échange, il rêve.", "Je l'ai. J'ai soufflé dessus et tout.", "Trouvée ! Je deviens accro, c'est ta faute.", "Elle est là, elle est belle, elle est à moi.", "Je l'ai eue. J'ai bousculé personne, presque.", "Trouvée. Bon, y a une trace de doigt. C'est pas la mienne." },
        montres = { "Oh, Auguste. Elle est à tomber.", "Je l'ai au poignet et je l'enlève plus.", "Trouvée ! Maintenant je vais être en retard avec classe.", "J'ai la montre. Ma mère va en faire une maladie.", "Je l'ai. Tout le monde regarde ma main.", "Trouvée. Jason dit que ça fait trop. N'importe quoi.", "C'est à moi. Elle était faite pour moi, d'ailleurs.", "Je l'ai ! Vas-y, demande-moi l'heure." },
    },
    au_revoir = {
        ecrira = { "Je vous écrirai dès qu'une pièce se présente.", "Je dois vous laisser, on m'attend pour une estimation.", "À très bientôt, je l'espère." },
        dispo = { "Je reste à votre disposition.", "Écrivez-moi, je dors fort peu.", "Mes hommages à votre moitié." },
    },
    presente = {
        "Bonsoir, je m'appelle Auguste Pell. J'ai vendu des objets de valeur pendant trente ans, jusqu'à ce qu'un juge me demande d'arrêter. J'ai encore le droit d'en parler, alors je cherche quelqu'un pour aller les chercher.",
    },
    echanges = {
        rire = { "Vous m'avez fait renverser mon thé.", "C'est très mal élevé, et très drôle.", "Je la replacerai dans un dîner." },
        emu = { "Vous me touchez. On me dit rarement ce genre de choses.", "Merci. J'avais besoin de l'entendre.", "Je suis heureux qu'elle soit chez vous." },
        choc = { "Je vous prie de m'excuser, j'aurais dû vous avertir.", "Prenez un verre d'eau, cela passera.", "J'ai connu des ventes plus mouvementées." },
        fier = { "Je m'incline, avec plaisir.", "Vous avez du style, il faut bien le reconnaître.", "Un peu de modestie, voyons. Mais bravo." },
        surprise = {
            seule = { "Je ne vous l'avais pas signalée, celle-là. Vous vous passez fort bien de moi.", "Voilà qui me surprend. Gardez-la à plat, je vous prie.", "Vous avez du flair. J'en prends note." },
            zone = { "Je ne vous l'avais pas signalée. Mes autres indications tiennent toujours.", "Belle surprise. Ce n'est toutefois pas la pièce que je vous ai indiquée.", "Vous avez du flair. Poursuivez tout de même la recherche en cours." },
        },
    },
    tons = {
        fier = { "Tout le monde regarde ma main", "Elle était faite pour moi", "elle est à moi" },
        emu = { "C'est joli", "J'avais les mêmes, gamin", "Bon tuyau, Auguste", "Elle est à tomber" },
        choc = { "Je deviens accro" },
        rire = { "Elle avance de dix minutes", "dans mon soutif", "en retard avec classe", "il rêve", "une trace de doigt", "bousculé personne" },
    },
}
