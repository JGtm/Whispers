// Les symboles des zones de la carte, a cote du nom d'un contact. Sur la carte, ils viennent du jeu (voir ICONES dans
// jeu.luau) ; la page ne peut pas les prendre, alors les memes formes sont dessinees ici, a plat, sans contour.
// Case de 64 x 64. Sans classe : une forme pleine ; t : un trait en creux ; n : une forme en creux. Ceux de
// IMAGES sont deja a nous : construire.py tire leur forme des images de la carte.
const IMAGES = ['flamant', 'doublon', 'ancre', 'patte', 'echelle', 'note', 'fantome', 'oeil', 'code', 'lune', 'rampe', 'parachute', 'lotus', 'cible', 'poisson', 'masque', 'maillot', 'carton'];
const FORMES = {
  carte: '<rect x="8" y="17" width="26" height="36" rx="4" transform="rotate(-14 21 35)"/><rect x="28" y="10" width="26" height="36" rx="4" transform="rotate(12 41 28)"/>',
  montre: '<path d="M22 6h20l2 12H20zM20 46h24l-2 12H22z"/><circle cx="32" cy="32" r="18"/><path class="t" d="M32 21v11l7 6"/>',
  lecture: '<path d="M32 17C25 10 15 9 6 11v39c9-2 19-1 26 5 7-6 17-7 26-5V11c-9-2-19-1-26 6z"/><path class="t" d="M32 17v38"/>',
  meteorite: '<path d="M12 30l17-15L46 7l11 12-5 20-19 17-23-3z"/><path class="t" d="M12 30l19 3 2 23M31 33l12-15 14 1M43 18l3-11M31 33l21 6"/>',
  bouteille: '<path d="M26 5h12v13c0 4 8 7 8 14v22a5 5 0 0 1-5 5H23a5 5 0 0 1-5-5V32c0-7 8-10 8-14z"/><path class="n" d="M25 33h14l-5 9 5 10H25l5-10z"/>',
  bombe: '<path d="M10 34a11 11 0 0 1 22 0v24H10zM15 12h12v9H15zM33 15l24-9v24l-24-9z"/><path class="t" d="M10 35h22"/>',
  photo: '<path d="M22 13h20l4 7h9a4 4 0 0 1 4 4v26a4 4 0 0 1-4 4H9a4 4 0 0 1-4-4V24a4 4 0 0 1 4-4h9z"/><circle class="t" cx="32" cy="36" r="10"/><path class="t" d="M11 27h5"/>',
  voiture: '<path d="M18 14h28l7 15 5 5v13h-5v7H43v-7H21v7H11v-7H6V34l5-5z"/><path class="n" d="M21 19h22l4 10H17z"/><path class="t" d="M12 39h8M44 39h8"/>',
  rencontre: '<ellipse cx="41" cy="20" rx="11" ry="13"/><path d="M27 51c1-11 7-15 14-15s15 4 16 15z"/><ellipse cx="23" cy="27" rx="11" ry="13"/><path d="M7 58c1-11 8-15 16-15s15 4 16 15z"/>',
  arme: '<path d="M8 15h48l2 6-3 8H37c-1 6-4 9-10 9h-4l-4 15H6l6-23-4-5z"/><path class="t" d="M24 30v6M13 22h36"/>',
  tresor: '<path d="M8 28c0-9 4-15 11-15h26c7 0 11 6 11 15v24H8z"/><path class="t" d="M8 29h16M40 29h16"/><path class="n" d="M32 24a5 5 0 0 1 3 9l2 9H27l2-9a5 5 0 0 1 3-9z"/>',
  coffre: '<rect x="8" y="8" width="48" height="48" rx="4"/><rect class="t" x="16" y="16" width="32" height="32" rx="2"/><circle class="n" cx="32" cy="32" r="6"/><path class="t" d="M24 24l16 16M40 24L24 40"/>',
  conteneur: '<path d="M5 16h54v33H5z"/><path class="t" d="M14 23v19M23 23v19M32 23v19M41 23v19M50 23v19"/>',
  inconnu: '<path d="M19 23C19 12 25 6 33 6c9 0 15 6 15 14 0 11-11 12-11 21H26c0-13 11-14 11-20 0-3-2-5-5-5s-4 2-4 7zM26 47h11v11H26z"/>',
  ici: '<circle cx="32" cy="32" r="26"/><path class="n" d="M27 14h10l-2 23h-6z"/><circle class="n" cx="32" cy="45" r="5"/>',
  banque: '<path d="M32 5l25 14v7H7v-7zM12 29h8v17h-8zM28 29h8v17h-8zM44 29h8v17h-8zM7 49h50v9H7z"/>',
  bijoux: '<path fill-rule="evenodd" d="M32 23a18 18 0 1 0 .1 0zm0 9a9 9 0 1 1-.1 0z"/><path d="M24 4h16l7 8-15 16-15-16z"/><path class="t" d="M18 12h28"/>',
  preteur: '<path d="M29 8h6v7c9 1 15 6 17 15H12c2-9 8-14 17-15z"/><circle cx="14" cy="35" r="9"/><circle cx="50" cy="35" r="9"/><circle cx="32" cy="48" r="9"/>',
  gang: '<path fill-rule="evenodd" d="M18 24V14a8 8 0 0 1 8-8h12a8 8 0 0 1 8 8v10h6l6 29a4 4 0 0 1-4 5H10a4 4 0 0 1-4-5l6-29zm8 0h12V14H26z"/><path class="n" d="M18 34h28v7H33l-3 4h-3l-2 7h-7l2-9z"/>',
  epave: '<path fill-rule="evenodd" d="M24 17a17 17 0 1 0 .1 0zm0 8a9 9 0 1 1-.1 0z"/><path d="M34 44l6-6 17 15-6 7z"/><circle cx="44" cy="22" r="7"/><circle cx="55" cy="9" r="5"/>',
};

// D'une seule couleur, celle du theme (voir .symbole dans pistes.css) : la forme sert de pochoir. Un symbole inconnu devient
// le "?". Le numero : deux pochoirs d'une page ne doivent pas porter le meme nom.
let pochoirs = 0;
function symbole(nom) {
  const e = document.createElement('span');
  e.className = 'symbole';
  if (IMAGES.includes(nom)) {
    e.className += ' image';
    e.style.setProperty('--forme', `url(symboles/${nom}.png)`);
    return e;
  }
  const id = `pochoir${++pochoirs}`;
  e.innerHTML = `<svg viewBox="0 0 64 64"><mask id="${id}">${FORMES[nom] || FORMES.inconnu}</mask><rect width="64" height="64" mask="url(#${id})"/></svg>`;
  return e;
}
