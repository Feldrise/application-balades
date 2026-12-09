// The past season, written by hand, shown as examples on the gift voucher page: the frise, the univers, the line
// under the amounts and the ideas under the preview when too few balades are upcoming. Nothing comes from the API.
//
// To rewrite every winter with the season just ended: the year, the figures, the univers and their balades, and the
// photos in assets/images/univers/ and assets/images/exemples/. The 2026 season was read from the production dump of
// 08/11/2026; the photos of the univers were sent by the guides on 06/12/2026, but the forest one, the cover of the
// balade 33.

/// The season shown as examples, and the one to come.
const exampleYear = 2026;
const nextYear = exampleYear + 1;

/// Outings held during the season, and among them those payable online, so with a voucher.
const exampleOutings = 85;
const examplePayableOutings = 74;

/// « Balades proposées en 2026, à titre d'exemple. Le programme 2027 sera différent, dans le même esprit. »
const exampleNotice = 'Balades proposées en $exampleYear, à titre d\'exemple. Le programme $nextYear sera différent, dans le même esprit.';

/// A kind of balade, with the photo chosen by the guides and its pitch.
enum Univers {
  champignons('Champignons et cueillette', 'Reconnaître, cueillir proprement, et parfois cuisiner.', 'champignons'),
  nuit('À la tombée de la nuit', 'Quand la lumière baisse, une autre nature se réveille.', 'nuit'),
  foret('Randonnées naturalistes', 'Une demi-journée en forêt, à tout observer.', 'foret'),
  faune('Oiseaux et grands animaux', 'Le chant des oiseaux au printemps, le brame du cerf en automne.', 'faune'),
  gourmand('Balades gourmandes', 'Petits fruits, plantes sauvages, et un bon repas pas loin.', 'gourmand');

  const Univers(this.title, this.pitch, this._photo);

  final String title;
  final String pitch;
  final String _photo;

  String get photo => 'assets/images/univers/$_photo.jpg';

  /// The balades of the season in this univers.
  List<ExampleBalade> get balades => [
    for (final balade in exampleSeason)
      if (balade.univers == this) balade,
  ];
}

/// A balade of the season shown as an example.
class ExampleBalade {
  const ExampleBalade({
    required this.title,
    required this.place,
    required this.months,
    required this.adult,
    this.reduced,
    required this.outings,
    required this.photo,
    required this.univers,
    required this.hook,
    this.duration = '1 h 30',
  });

  final String title;
  final String place;

  /// When it was held: « juillet à octobre ».
  final String months;

  /// The adult and reduced tariffs, in whole euros.
  final int adult;
  final int? reduced;

  /// Outings held; 0 when offered then cancelled.
  final int outings;

  /// The identifier of the balade, naming its cover in assets/images/exemples/.
  final int photo;
  final Univers univers;
  final String hook;
  final String duration;

  String get photoAsset => 'assets/images/exemples/$photo.jpg';
}

const exampleSeason = [
  ExampleBalade(
    title: 'Des champignons toute l\'année !',
    place: 'Parc des Gayeulles, Rennes',
    months: 'avril',
    adult: 10,
    reduced: 7,
    outings: 1,
    photo: 29,
    univers: Univers.champignons,
    hook: 'Les champignons qu\'on croise toute l\'année sans les remarquer, et ceux du printemps.',
    duration: '2 h',
  ),
  ExampleBalade(
    title: 'Randonnée naturaliste en forêt de Rennes',
    place: 'Forêt de Rennes',
    months: 'mai et juin',
    adult: 40,
    reduced: 20,
    outings: 3,
    photo: 30,
    univers: Univers.foret,
    hook: '7 km entre hêtres et chênes centenaires : plantes comestibles, oiseaux, champignons et lichens.',
    duration: '4 h',
  ),
  ExampleBalade(
    title: 'L\'opéra des oiseaux aux Gayeulles',
    place: 'Parc des Gayeulles, Rennes',
    months: 'mai et juin',
    adult: 10,
    reduced: 7,
    outings: 2,
    photo: 31,
    univers: Univers.faune,
    hook: 'En pleine nidification, entre chants et ballets pour défendre son territoire.',
    duration: '2 h',
  ),
  ExampleBalade(
    title: 'Randonnée naturaliste en forêt de Brocéliande',
    place: 'Forêt de Paimpont',
    months: 'juillet',
    adult: 50,
    reduced: 25,
    outings: 2,
    photo: 36,
    univers: Univers.foret,
    hook: 'Une boucle de 5 km : arbres, plantes, champignons, oiseaux et usages historiques de la forêt.',
    duration: '3 h',
  ),
  ExampleBalade(
    title: 'Entre chien et loup',
    place: 'Paimpont',
    months: 'juillet à octobre',
    adult: 20,
    reduced: 15,
    outings: 26,
    photo: 62,
    univers: Univers.nuit,
    hook: 'Chauves-souris, cri de l\'effraie des clochers et parfum des roses le soir.',
  ),
  ExampleBalade(
    title: 'Balade au crépuscule',
    place: 'Concoret',
    months: 'juillet à octobre',
    adult: 20,
    reduced: 15,
    outings: 16,
    photo: 70,
    univers: Univers.nuit,
    hook: 'En tout petit groupe, 5 km de zone humide, de bocage et de prairie, avec ses cinq sens.',
  ),
  ExampleBalade(
    title: 'Balade apéritive dans la nature',
    place: 'Paimpont, au pont du secret',
    months: 'juillet et août',
    adult: 20,
    reduced: 15,
    outings: 5,
    photo: 43,
    univers: Univers.gourmand,
    hook: 'Forêt, clairière et ruisseau avant le dîner, et peut-être l\'engoulevent.',
  ),
  ExampleBalade(
    title: 'Balade digestive dans la nature',
    place: 'Paimpont, au pont du secret',
    months: 'juillet et août',
    adult: 20,
    reduced: 15,
    outings: 5,
    photo: 46,
    univers: Univers.gourmand,
    hook: 'Après un bon repas au restaurant partenaire, marcher à la tombée du jour.',
    duration: '2 h',
  ),
  ExampleBalade(
    title: 'Initiation à la cueillette des champignons',
    place: 'Forêts de Rennes et de Paimpont',
    months: 'septembre à novembre',
    adult: 30,
    reduced: 20,
    outings: 16,
    photo: 93,
    univers: Univers.champignons,
    hook: 'Cèpes et chanterelles : reconnaître, éviter les confusions, et rentrer avec sa récolte.',
    duration: '2 h 30',
  ),
  ExampleBalade(
    title: 'À l\'écoute du brame du cerf',
    place: 'Forêt de Brocéliande',
    months: 'septembre et octobre',
    adult: 25,
    reduced: 15,
    outings: 2,
    photo: 91,
    univers: Univers.faune,
    hook: 'En petit groupe, sur le territoire du seigneur des forêts, l\'oreille tendue.',
    duration: '2 h 30',
  ),
  ExampleBalade(
    title: 'Cueillette de champignons et cuisine au feu de bois',
    place: 'Forêt de Rennes',
    months: 'octobre',
    adult: 80,
    outings: 0,
    photo: 90,
    univers: Univers.champignons,
    hook: 'Cueillir le matin, cuisiner son repas sauvage au feu de bois. Une journée entière.',
    duration: '7 h',
  ),
  ExampleBalade(
    title: 'Les petits fruits du bocage',
    place: 'Concoret',
    months: 'octobre et novembre',
    adult: 20,
    reduced: 15,
    outings: 5,
    photo: 116,
    univers: Univers.gourmand,
    hook: 'Rouges, bleus, blancs : comestibles ou toxiques ? Et quels animaux en profitent ?',
  ),
  ExampleBalade(
    title: 'Les vrais monstres de la nuit',
    place: 'Paimpont',
    months: 'novembre',
    adult: 20,
    reduced: 15,
    outings: 4,
    photo: 118,
    univers: Univers.nuit,
    hook: 'Chauves-souris, crapauds, salamandres et chouettes : prenez votre courage à deux mains.',
  ),
];
