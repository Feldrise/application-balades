// PROTOTYPE — throwaway (branche proto/bon-cadeau-hors-saison). Les balades 2026, recopiées à la main du dump de
// production du 08/11/2026 (api/docker/backups/prod_20261108_anonymized.sql), photos réduites dans
// assets/prototype/saison2026/. Rien ne vient de l'API.

enum Univers {
  // Photos choisies par les guides (WhatsApp du 06/12/2026), sauf les randonnées : photo de la balade 33
  champignons('Champignons et cueillette', 'Reconnaître, cueillir proprement, et parfois cuisiner.', 'univers_champignons'),
  nuit('À la tombée de la nuit', 'Quand la lumière baisse, une autre nature se réveille.', 'univers_nuit'),
  foret('Randonnées naturalistes', 'Une demi-journée en forêt, à tout observer.', '33'),
  faune('Oiseaux et grands animaux', 'Le chant des oiseaux au printemps, le brame du cerf en automne.', 'univers_faune'),
  gourmand('Balades gourmandes', 'Petits fruits, plantes sauvages, et un bon repas pas loin.', 'univers_gourmand');

  const Univers(this.title, this.pitch, this.photo);

  final String title;
  final String pitch;
  final String photo;

  String get asset => 'assets/prototype/saison2026/$photo.jpg';
}

enum Saison {
  printemps('Printemps', 'avril à juin'),
  ete('Été', 'juillet et août'),
  automne('Automne', 'septembre à novembre');

  const Saison(this.title, this.months);

  final String title;
  final String months;
}

class Balade2026 {
  const Balade2026({
    required this.title,
    required this.place,
    required this.months,
    required this.adult,
    this.reduced,
    required this.outings,
    required this.photo,
    required this.online,
    required this.univers,
    required this.saison,
    required this.hook,
    this.duration = '1 h 30',
  });

  final String title;
  final String place;
  final String months;
  final int adult;
  final int? reduced;

  /// Sorties maintenues en 2026 (0 = proposée puis annulée).
  final int outings;
  final int photo;

  /// Payable en ligne en 2026, donc payable avec un bon.
  final bool online;
  final Univers univers;
  final Saison saison;
  final String hook;
  final String duration;

  String get asset => photoAsset(photo);
  String get price => reduced == null ? '$adult €' : '$adult € · réduit $reduced €';
}

String photoAsset(int id) => 'assets/prototype/saison2026/$id.jpg';

const saison2026 = [
  Balade2026(
    title: 'Des champignons toute l\'année !',
    place: 'Parc des Gayeulles, Rennes',
    months: 'avril',
    adult: 10,
    reduced: 7,
    outings: 1,
    photo: 29,
    online: true,
    univers: Univers.champignons,
    saison: Saison.printemps,
    hook: 'Les champignons qu\'on croise toute l\'année sans les remarquer, et ceux du printemps.',
    duration: '2 h',
  ),
  Balade2026(
    title: 'Randonnée naturaliste en forêt de Rennes',
    place: 'Forêt de Rennes',
    months: 'mai et juin',
    adult: 40,
    reduced: 20,
    outings: 3,
    photo: 30,
    online: true,
    univers: Univers.foret,
    saison: Saison.printemps,
    hook: '7 km entre hêtres et chênes centenaires : plantes comestibles, oiseaux, champignons et lichens.',
    duration: '4 h',
  ),
  Balade2026(
    title: 'L\'opéra des oiseaux aux Gayeulles',
    place: 'Parc des Gayeulles, Rennes',
    months: 'mai et juin',
    adult: 10,
    reduced: 7,
    outings: 2,
    photo: 31,
    online: false,
    univers: Univers.faune,
    saison: Saison.printemps,
    hook: 'En pleine nidification, entre chants et ballets pour défendre son territoire.',
    duration: '2 h',
  ),
  Balade2026(
    title: 'Randonnée naturaliste en forêt de Brocéliande',
    place: 'Forêt de Paimpont',
    months: 'juillet',
    adult: 50,
    reduced: 25,
    outings: 2,
    photo: 36,
    online: false,
    univers: Univers.foret,
    saison: Saison.ete,
    hook: 'Une boucle de 5 km : arbres, plantes, champignons, oiseaux et usages historiques de la forêt.',
    duration: '3 h',
  ),
  Balade2026(
    title: 'Entre chien et loup',
    place: 'Paimpont',
    months: 'juillet à octobre',
    adult: 20,
    reduced: 15,
    outings: 26,
    photo: 62,
    online: true,
    univers: Univers.nuit,
    saison: Saison.ete,
    hook: 'Chauves-souris, cri de l\'effraie des clochers et parfum des roses le soir.',
  ),
  Balade2026(
    title: 'Balade au crépuscule',
    place: 'Concoret',
    months: 'juillet à octobre',
    adult: 20,
    reduced: 15,
    outings: 16,
    photo: 70,
    online: true,
    univers: Univers.nuit,
    saison: Saison.ete,
    hook: 'En tout petit groupe, 5 km de zone humide, de bocage et de prairie, avec ses cinq sens.',
  ),
  Balade2026(
    title: 'Balade apéritive dans la nature',
    place: 'Paimpont, au pont du secret',
    months: 'juillet et août',
    adult: 20,
    reduced: 15,
    outings: 5,
    photo: 43,
    online: true,
    univers: Univers.gourmand,
    saison: Saison.ete,
    hook: 'Forêt, clairière et ruisseau avant le dîner, et peut-être l\'engoulevent.',
  ),
  Balade2026(
    title: 'Balade digestive dans la nature',
    place: 'Paimpont, au pont du secret',
    months: 'juillet et août',
    adult: 20,
    reduced: 15,
    outings: 5,
    photo: 46,
    online: false,
    univers: Univers.gourmand,
    saison: Saison.ete,
    hook: 'Après un bon repas au restaurant partenaire, marcher à la tombée du jour.',
    duration: '2 h',
  ),
  Balade2026(
    title: 'Initiation à la cueillette des champignons',
    place: 'Forêts de Rennes et de Paimpont',
    months: 'septembre à novembre',
    adult: 30,
    reduced: 20,
    outings: 16,
    photo: 93,
    online: true,
    univers: Univers.champignons,
    saison: Saison.automne,
    hook: 'Cèpes et chanterelles : reconnaître, éviter les confusions, et rentrer avec sa récolte.',
    duration: '2 h 30',
  ),
  Balade2026(
    title: 'À l\'écoute du brame du cerf',
    place: 'Forêt de Brocéliande',
    months: 'septembre et octobre',
    adult: 25,
    reduced: 15,
    outings: 2,
    photo: 91,
    online: false,
    univers: Univers.faune,
    saison: Saison.automne,
    hook: 'En petit groupe, sur le territoire du seigneur des forêts, l\'oreille tendue.',
    duration: '2 h 30',
  ),
  Balade2026(
    title: 'Cueillette de champignons et cuisine au feu de bois',
    place: 'Forêt de Rennes',
    months: 'octobre',
    adult: 80,
    outings: 0,
    photo: 90,
    online: true,
    univers: Univers.champignons,
    saison: Saison.automne,
    hook: 'Cueillir le matin, cuisiner son repas sauvage au feu de bois. Une journée entière.',
    duration: '7 h',
  ),
  Balade2026(
    title: 'Les petits fruits du bocage',
    place: 'Concoret',
    months: 'octobre et novembre',
    adult: 20,
    reduced: 15,
    outings: 5,
    photo: 116,
    online: true,
    univers: Univers.gourmand,
    saison: Saison.automne,
    hook: 'Rouges, bleus, blancs : comestibles ou toxiques ? Et quels animaux en profitent ?',
  ),
  Balade2026(
    title: 'Les vrais monstres de la nuit',
    place: 'Paimpont',
    months: 'novembre',
    adult: 20,
    reduced: 15,
    outings: 4,
    photo: 118,
    online: true,
    univers: Univers.nuit,
    saison: Saison.automne,
    hook: 'Chauves-souris, crapauds, salamandres et chouettes : prenez votre courage à deux mains.',
  ),
];

/// Les chiffres de la saison, comptés sur le dump : sorties maintenues, balades différentes, payables en ligne.
const sorties2026 = 85;
const balades2026 = 17;
const sortiesEnLigne2026 = 74;


/// Ce que [amount] aurait offert en 2026 : les balades payables en ligne, de la plus « remplie » à la moins.
List<(Balade2026, int)> whatItBuys(int amount, {int max = 3}) {
  final seen = <int>{};
  final out = <(Balade2026, int)>[];
  final candidates = saison2026.where((b) => b.outings > 0 && b.adult <= amount).toList()
    ..sort((a, b) => (amount % a.adult).compareTo(amount % b.adult));
  for (final b in candidates) {
    if (!seen.add(b.adult)) continue;
    out.add((b, amount ~/ b.adult));
    if (out.length == max) break;
  }
  return out;
}

String places(int n) => n == 1 ? '1 place' : '$n places';
