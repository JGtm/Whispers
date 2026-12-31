// Appli "Whispers". Elle n'invente rien : tout ce qui s'affiche, textes compris, vient du mod
// (canal_pistes.luau). La navigation a la manette et au clavier est celle de phone-kit.
const $ = (id) => document.getElementById(id);
const GROUPE = ['jason', 'lucia'];
let vue = { nom: 'liste' };
let etat = null;

// Une liste vide de Luau arrive ici comme un objet vide.
const tableau = (x) => (Array.isArray(x) ? x : []);

function creer(balise, classe, ...enfants) {
  const e = document.createElement(balise);
  if (classe) e.className = classe;
  e.append(...enfants.filter((x) => x !== null && x !== undefined));
  return e;
}

// Un ! ou un ? ne commence jamais une ligne.
const insecable = (texte) => texte.replace(/ ([!?:;»])/g, '\u00a0$1').replace(/« /g, '«\u00a0');

function icone(trace) {
  const e = creer('span', 'icone');
  e.innerHTML = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">${trace}</svg>`;
  return e.firstChild;
}
const RETOUR = '<path d="M15 5l-7 7 7 7"/>';
const ENVOYER = '<circle cx="12" cy="12" r="11" fill="currentColor" stroke="none"/><path d="M9.500 7.500l7 4.500-7 4.500z" fill="#fff" stroke="none"/>';
const COCHE = '<path d="M4.5 12.5l5 5 10-11"/>';
const LIEU = '<path d="M12 21s7-6.2 7-11.5a7 7 0 0 0-14 0C5 14.8 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>';
const CARNET = '<path d="M6 3h11a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H6z"/><path d="M6 3v18M10 8h5M10 12h5"/>';
const REGLAGES = '<path d="M4 7h9M19 7h1M4 17h1M11 17h9"/><circle cx="16" cy="7" r="2.6"/><circle cx="8" cy="17" r="2.6"/>';

// Les couleurs et les visages choisis. Gardes aussi par la page : elle s'ouvre avec, sans attendre la reponse du mod.
function habiller({ theme, bulles, portraits }) {
  Object.assign(document.documentElement.dataset, { theme, bulles, portraits });
}
try { habiller(JSON.parse(localStorage.getItem('apparence'))); } catch { /* premiere ouverture : celles de pistes.css */ }

// Une couleur stable par contact, tiree de son identifiant.
function teinte(id) {
  let n = 0;
  for (const c of id) n = (n * 31 + c.charCodeAt(0)) % 360;
  return `hsl(${n} var(--vif))`;
}

// Les photos de Jason et de Lucia viennent du jeu du joueur (photos/get-photos.ps1). Sans elles, leur initiale.
const sansPhoto = new Set();
function portrait(id, petit) {
  const classe = petit ? 'portrait petit' : 'portrait';
  const initiale = () => creer('span', `${classe} initiale ${id}`, id[0].toUpperCase());
  if (sansPhoto.has(id)) return initiale();
  const e = creer('img', classe), duJeu = GROUPE.includes(id);
  if (duJeu) e.addEventListener('error', () => { sansPhoto.add(id); e.replaceWith(initiale()); });
  const dossier = !duJeu && document.documentElement.dataset.portraits === 'avatars' ? 'avatars' : 'portraits';
  e.src = `${dossier}/${id}.${duJeu ? 'png' : 'webp'}`;
  return e;
}

// Le nom d'un contact, puis les symboles de ses zones ouvertes : les memes que sur la carte.
function nomme(nom, symboles) {
  const s = tableau(symboles);
  return creer('b', '', nom, s.length ? creer('span', 'symboles', ...s.map(symbole)) : null);
}

function bouton(classe, cle, action, ...enfants) {
  const b = creer('button', classe, ...enfants);
  b.dataset.cle = cle;
  b.addEventListener('click', action);
  return b;
}

// Remplace l'ecran. Le focus revient sur le meme element s'il existe encore, sinon sur `defaut`.
function montrer(tete, page, defaut) {
  const avant = document.querySelector('.pk-focus');
  const cle = avant && avant.dataset.cle;
  $('tete').replaceChildren(...tete);
  $('page').replaceChildren(...page);
  const tous = [...document.querySelectorAll('[data-cle]')];
  const cible = tous.find((e) => e.dataset.cle === cle) || tous.find((e) => e.dataset.cle === defaut) || tous[0];
  if (cible) cible.setAttribute('autofocus', '');
}

function liste() {
  const t = etat.reglages.textes;
  const lignes = tableau(etat.conversations).map((c) => {
    const d = c.dernier; // absent : ce contact n'a rien ecrit, mais on peut deja lui demander une piste
    const haut = creer('div', 'haut', nomme(c.nom, c.symboles), d && d.horloge ? creer('time', '', d.horloge) : null);
    const extrait = creer('div', d ? 'extrait' : 'extrait muet', d ? (d.moi ? `${d.nom} : ` : '') + d.texte : t.demander);
    const b = bouton(c.non_lus ? 'ligne non-lu' : 'ligne', `c:${c.id}`, () => aller({ nom: 'conversation', id: c.id }),
      portrait(c.contact), creer('div', 'milieu', haut, creer('div', 'type', c.type), extrait),
      c.non_lus ? creer('span', 'pastille', String(c.non_lus)) : null);
    b.style.setProperty('--teinte', teinte(c.contact));
    return b;
  });
  montrer([creer('h1', '', t.titre), bouton('rond', 'carnet', () => aller({ nom: 'carnet' }), icone(CARNET)), bouton('rond', 'reglages', () => aller({ nom: 'reglages' }), icone(REGLAGES))],
    lignes.length ? lignes : [creer('div', 'vide', t.vide)], lignes.length ? lignes[0].dataset.cle : 'reglages');
}

// Sous la piste, sa zone de recherche : la choisir met le GPS du jeu dessus, la choisir encore l'enleve.
function zone(z) {
  const t = etat.reglages.textes;
  return bouton(z.gps ? 'zone suivie' : 'zone', `g:${z.code}`, () => demander('pistes.gps', z.code, !z.gps),
    icone(LIEU), creer('span', '', creer('b', '', z.titre), creer('small', '', z.gps ? t.gps_pose : t.gps)));
}

// La meme carte une fois l'indice termine : le quartier, coche si la chose a ete trouvee. Plus rien a choisir.
function zoneFinie(z) {
  return creer('div', 'zone finie', icone(z.trouvee ? COCHE : LIEU), creer('span', '', creer('b', '', z.titre)));
}

// La conversation a l'ecran, message par message, par adresse (n). Le mod n'envoie que les derniers ; ceux d'avant
// arrivent par paquets quand on remonte, et restent la tant qu'on ne quitte pas la conversation.
let fil = null;
function rassembler(c) {
  const recus = tableau(c.messages);
  if (!c.debut) return recus; // pas d'historique : seulement ce que le mod envoie
  const cle = `${c.id}|${c.epoque}`;
  if (!fil || fil.cle !== cle) fil = { cle, id: c.id, par: new Map(), debut: c.debut, demande: false };
  fil.c = c;
  // Une zone ouverte est toujours parmi les derniers. Copier : `recus` contient deja ces memes messages quand les anciens arrivent.
  fil.par.forEach((m, n) => fil.par.set(n, { ...m, zone: null }));
  recus.forEach((m) => fil.par.set(m.n, m));
  if (fil.debut) fil.debut = Math.min(fil.debut, c.debut);
  return [...fil.par.values()].sort((a, b) => a.n - b.n);
}

const MARGE = 500; // pixels avant le haut du fil ou l'on demande la suite
function remonter() {
  if (vue.nom !== 'conversation' || !fil || fil.id !== vue.id || !fil.debut || fil.demande || hauteur !== null || scrollY > MARGE) return;
  fil.demande = true;
  demander('pistes.anciens', fil.id, fil.debut);
}

function ajouterAnciens(v) {
  if (!fil || !fil.demande || v.id !== fil.id || v.avant !== fil.debut) return;
  const y = scrollY, h = document.body.getBoundingClientRect().height; // au dixieme de pixel : scrollHeight arrondit
  fil.debut = v.debut || 0; // 0 : plus rien avant
  fil.demande = false;
  tableau(v.messages).forEach((m) => { if (!fil.par.has(m.n)) fil.par.set(m.n, { ...m, zone: null }); });
  if (vue.nom !== 'conversation' || vue.id !== fil.id) return;
  conversation(fil.c);
  placer(y + document.body.getBoundingClientRect().height - h); // ce qu'on lisait ne bouge pas
}

function conversation(c) {
  const bulles = [], zones = [], messages = rassembler(c);
  messages.forEach((m, i) => {
    const suite = i > 0 && messages[i - 1].de === m.de;
    const qui = suite ? null : creer('div', 'qui', m.nom, m.horloge ? creer('time', '', m.horloge) : null);
    const e = creer('div', `message ${m.moi ? 'moi ' : ''}${m.de}`, m.moi ? null : portrait(m.de, true),
      creer('div', '', qui, ...tableau(m.bulles).map((b) => creer('div', 'bulle', insecable(b))), m.zone ? zone(m.zone) : m.finie ? zoneFinie(m.finie) : null));
    if (m.zone) zones.push(`g:${m.zone.code}`);
    if (!GROUPE.includes(m.de)) e.style.setProperty('--teinte', teinte(m.de));
    bulles.push(e);
  });
  if (c.ecrit) {
    // La visee attend ici : un appui de trop ne fait rien, et la premiere reponse la prend quand elle arrive.
    const points = creer('div', 'bulle', '•••');
    points.dataset.cle = 'ecrit';
    points.dataset.focus = '';
    bulles.push(creer('div', 'message ecrit', portrait(c.contact, true), creer('div', '', points)));
  }
  // Comme dans le jeu : les reponses sont deja ecrites, en bas du fil. L'avion suit celle qu'on vise.
  const choix = tableau(c.choix).map((x) => bouton(`reponse ${c.auteur}`, `r:${x.id}`, () => {
    demander('pistes.repondre', c.id, x.id);
  }, creer('span', 'bulle', insecable(x.texte)), icone(ENVOYER)));
  // Plusieurs zones ouvertes : dire de laquelle parlent les reponses.
  const cible = choix.length && c.cible ? creer('div', 'pastille', c.cible) : null;
  // Rien a envoyer : une pastille dit pourquoi, au lieu d'un silence. Visee d'abord, pour que le fil descende jusqu'a elle.
  const pause = !choix.length && !c.ecrit && c.pause ? creer('div', 'pastille', c.pause) : null;
  if (pause) {
    pause.dataset.cle = 'pause';
    pause.dataset.focus = '';
  }
  const defaut = choix.length ? `r:${c.choix[0].id}` : c.ecrit ? 'ecrit' : pause ? 'pause' : zones[zones.length - 1];
  // Sans rien a viser dans le fil, le retour devient le seul element a viser : haut et bas font alors defiler.
  const retour = defaut ? creer('span', 'rond', icone(RETOUR)) : bouton('rond', 'retour', () => aller(precedente()), icone(RETOUR));
  const noms = creer('div', 'noms', nomme(c.nom, c.symboles), creer('span', '', c.participants.map((p) => (p.id === 'host' ? p.nom : p.nom.split(' ')[0])).join(', ')));
  montrer([retour, portrait(c.contact), noms], [creer('div', 'fil', ...bulles, cible, pause, ...choix)], defaut || 'retour');
  atteignables(true); // jusqu'a ce que le fil soit a sa place, voir placer
}

// phone-kit vise l'element le plus proche, meme loin de l'ecran, et ne fait defiler que s'il n'y en a pas. Dans un fil,
// seul ce qui se voit en entier se vise : la croix fait donc defiler tout le reste, sans sauter de texte.
const TETE = 64; // hauteur de l'en-tete, voir pistes.css
function atteignables(aucun) {
  document.querySelectorAll('.fil [data-cle]').forEach((e) => {
    const { top, bottom } = e.getBoundingClientRect();
    const oui = !aucun && top >= TETE - 1 && bottom <= innerHeight + 1;
    if (e.tagName === 'BUTTON') e.disabled = !oui;
    else e.toggleAttribute('data-focus', oui);
  });
}

// Le carnet : les zones ouvertes, la plus proche d'abord, puis ce qui est trouve avec chaque contact.
function carnet(c) {
  const t = etat.reglages.textes;
  const zones = tableau(c.zones), contacts = tableau(c.contacts), rumeurs = tableau(c.rumeurs);
  const voir = (l) => () => aller({ nom: 'conversation', id: l.id, de: 'carnet' });
  const bloc = (titre, lignes, aide) => (lignes.length ? [creer('div', 'titre', titre, aide ? creer('small', '', aide) : null), creer('div', 'bloc', ...lignes)] : []);
  const lignes = [
    creer('div', 'resume', portrait('host'), creer('div', '', creer('b', '', t.carnet_trouvees.replace('{n}', c.trouvees)),
      creer('small', '', t.carnet_bilan.replace('{z}', zones.length).replace('{r}', c.elucidees)))),
    ...bloc(t.carnet_zones, zones.map((z) => bouton(z.gps ? 'rangee suivie' : 'rangee', `z:${z.code}`, () => demander('pistes.gps', z.code, !z.gps),
      portrait(z.contact), creer('span', '', z.nom, creer('span', 'symboles', symbole(z.symbole)), creer('small', '', z.gps ? t.gps_pose : z.lieu || '')),
      creer('span', 'loin', z.gps ? icone(LIEU) : null, creer('b', '', z.distance || ''), creer('small', '', z.precision)))), t.carnet_gps),
    ...bloc(t.carnet_contacts, contacts.map((l) => {
      const barre = creer('i', `barre ${l.couleur}`, creer('i', ''));
      barre.firstChild.style.width = `${l.total ? (100 * l.n) / l.total : 0}%`;
      return bouton('rangee', `c:${l.id}`, voir(l), portrait(l.contact),
        creer('span', '', creer('span', 'compte', creer('span', '', l.nom), creer('b', '', `${l.n} / ${l.total}`)), creer('small', '', l.type), barre));
    })),
    ...bloc(t.carnet_rumeurs, rumeurs.map((l) => bouton('rangee', `c:${l.id}`, voir(l), portrait(l.contact), creer('span', '', l.nom), creer('b', '', String(l.n))))),
    c.autres ? creer('div', 'autres', t.carnet_autres) : null,
  ].filter(Boolean);
  const premier = zones.length ? `z:${zones[0].code}` : contacts.length ? `c:${contacts[0].id}` : rumeurs.length ? `c:${rumeurs[0].id}` : 'retour';
  const retour = premier === 'retour' ? bouton('rond', 'retour', () => aller({ nom: 'liste' }), icone(RETOUR)) : creer('span', 'rond', icone(RETOUR));
  montrer([retour, creer('h1', '', t.carnet)], lignes, premier);
}

function reglages() {
  const r = etat.reglages, t = r.textes, v = r.valeurs;
  const choisir = (nom, options) => {
    const s = creer('select', '', ...options.map(([valeur, texte]) => {
      const o = creer('option', '', texte);
      o.value = String(valeur);
      o.selected = valeur === v[nom];
      return o;
    }));
    s.dataset.cle = `s:${nom}`;
    s.addEventListener('change', () => {
      v[nom] = typeof v[nom] === 'number' ? Number(s.value) : s.value;
      habiller(v); // sans attendre le mod
      montrerVisages();
      demander('pistes.regler', nom, v[nom]);
    });
    return creer('label', 'rangee', creer('span', '', t[nom]), s);
  };
  const cocher = (nom, coche, inverse, texte, detail) => {
    const i = creer('input');
    i.type = 'checkbox';
    i.checked = coche;
    i.dataset.cle = `s:${nom}`;
    i.addEventListener('change', () => demander('pistes.regler', nom, inverse ? !i.checked : i.checked));
    return creer('label', 'rangee', creer('span', '', texte, detail ? creer('small', '', detail) : null), i);
  };
  // Trois messages sous les couleurs, pour voir ce que l'on choisit. Comme dans un fil : a droite, le personnage joue.
  const exemple = (id) => creer('div', `message ${id === r.auteur ? 'moi ' : ''}${id}`, id === r.auteur ? null : portrait(id, true),
    creer('div', 'bulle', insecable(t[`apercu_${id}`])));
  const apercu = creer('div', 'apercu', ...['host', ...GROUPE.filter((id) => id !== r.auteur), r.auteur].map(exemple));
  const visages = creer('div', 'visages');
  const montrerVisages = () => visages.replaceChildren(...r.contacts.filter((c) => c.id !== 'host').slice(0, 6).map((c) => portrait(c.contact)));
  montrerVisages();
  const credit = creer('div', 'credit', ...r.credits.flatMap((c) => [creer('strong', '', c.titre), ...c.textes.map((x) => creer('p', '', x))]), creer('p', '', `Version ${r.version}`));
  credit.dataset.cle = 'credit';
  credit.dataset.focus = '';
  montrer([creer('span', 'rond', icone(RETOUR)), creer('h1', '', t.reglages)], [
    creer('div', 'titre', t.apparence),
    creer('div', 'bloc',
      choisir('theme', r.themes.map((x) => [x, t[`theme_${x}`]])),
      choisir('bulles', r.bulles.map((x) => [x, t[`bulles_${x}`]])), apercu,
      choisir('portraits', r.portraits.map((x) => [x, t[`portraits_${x}`]])), visages),
    creer('div', 'titre', t.pistes),
    creer('div', 'bloc',
      choisir('frequence', r.frequences.map((f) => [f, t[`frequence_${f}`]])),
      choisir('astuces', r.astuces.map((f) => [f, t[`astuces_${f}`]])),
      choisir('max_actives', [1, 2, 3, 4, 5].map((n) => [n, String(n)])),
      choisir('carte', r.cartes.map((c) => [c, t[`carte_${c}`]])),
      choisir('zones', r.zones.map((z) => [z, t[`zones_${z}`]])),
      choisir('langue', [['auto', t.langue_auto], ['fr', 'Français'], ['en', 'English'], ['es', 'Español']]),
      cocher('geste', v.geste, false, t.geste),
      cocher('tous', v.tous, false, t.tous, t.tous_detail),
      v.suivi === undefined ? null : cocher('suivi', v.suivi, false, t.suivi, t.suivi_detail)), // absent : VISE trop ancien
    creer('div', 'titre', t.contacts),
    creer('div', 'bloc', ...r.contacts.map((c) => cocher(`coupe:${c.id}`, !c.coupe, true, c.nom, c.type))),
    creer('div', 'titre', t.credits),
    creer('div', 'bloc', credit),
  ], 's:theme');
}

// Hauteur ou mettre le fil, une fois la page dessinee. Tout en bas, elle l'emporte sur les dessins qui suivent aussitot.
const BAS = 1e9;
let hauteur = null;
function placer(y) {
  hauteur = hauteur === BAS ? BAS : y;
  requestAnimationFrame(() => {
    if (hauteur !== null) window.scrollTo(0, hauteur);
    hauteur = null;
    atteignables();
    remonter();
  });
}

let numero = 0;
let vus = ''; // conversation et messages arrives (le fil n'en garde que 20) : un simple rafraichissement ne deplace pas la lecture
async function dessiner() {
  const n = ++numero;
  try {
    const e = await phone.call('pistes.etat', vue.nom);
    const c = vue.nom === 'conversation' ? await phone.call('pistes.conversation', vue.id)
      : vue.nom === 'carnet' ? await phone.call('pistes.carnet') : null;
    if (c && c.partiel) return; // pistes.change suit, avec la conversation ou le carnet en entier
    if (n !== numero) return; // un dessin plus recent est en route
    etat = e;
    document.documentElement.lang = e.reglages.langue;
    const { theme, bulles, portraits } = e.reglages.valeurs;
    habiller({ theme, bulles, portraits });
    try { localStorage.setItem('apparence', JSON.stringify({ theme, bulles, portraits })); } catch { /* la page attendra le mod */ }
    if (vue.nom === 'reglages') reglages();
    else if (vue.nom === 'carnet') carnet(c);
    else if (c) {
      const y = window.scrollY, avant = vus;
      const enBas = y + innerHeight >= document.documentElement.scrollHeight - 4;
      vus = `${c.id}:${c.suite}`;
      conversation(c);
      placer(vus !== avant || enBas ? BAS : y); // qui etait en bas y reste : les reponses arrivent apres le message
    }
    else { vue = { nom: 'liste' }; liste(); }
  } catch (err) {
    phone.log(`pistes : ${err.message}`);
    if (n === numero) setTimeout(dessiner, 1000);
  }
}

async function demander(fn, ...args) {
  try { await phone.call(fn, ...args); } catch (err) { phone.log(`${fn} : ${err.message}`); dessiner(); }
}

// Une conversation ouverte depuis le carnet y ramene.
const precedente = () => ({ nom: vue.de || 'liste' });

function aller(v) {
  // Revenir en arriere remet le focus sur ce qu'on quitte.
  const quitte = vue;
  vue = v;
  const cle = quitte.id ? `c:${quitte.id}` : v.nom === 'liste' ? quitte.nom : '';
  const f = document.querySelector('.pk-focus');
  if (f) f.dataset.cle = cle;
  vus = '';
  fil = null;
  window.scrollTo(0, 0);
  dessiner();
}

addEventListener('phone-back', (e) => {
  if (vue.nom === 'liste') return; // phone-kit ferme l'appli
  e.preventDefault();
  aller(precedente());
});
phone.on('pistes.change', () => dessiner());
phone.on('pistes.anciens', ajouterAnciens);
addEventListener('scroll', () => { atteignables(); remonter(); });
dessiner();
