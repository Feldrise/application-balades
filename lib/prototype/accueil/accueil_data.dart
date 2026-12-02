// PROTOTYPE — throwaway (branche proto/accueil-navigation). Données fictives et textes du site vitrine, en dur.
// Balades inventées à partir du programme du site ; textes et photos de l'inventaire du site vitrine.
import 'package:balade/prototype/charte/chartes.dart';

class ProtoGuide {
  const ProtoGuide(this.name, this.firstName, this.photo, this.pitch, this.topics);
  final String name, firstName, photo, pitch;
  final List<String> topics;
}

const vera = ProtoGuide(
  'Vera Lorenzetti',
  'Vera',
  'assets/prototype/guide-photo-vera.jpg',
  'Écologue, secrétaire de la Société Mycologique de Rennes. Balades, ateliers et conférences sur les champignons, les plantes et l\'écologie.',
  ['Champignons', 'Plantes', 'Écologie'],
);
const valentin = ProtoGuide(
  'Valentin Legendre',
  'Valentin',
  'assets/prototype/guide-photo-valentin.jpg',
  'Animateur nature, ornithologue de cœur. Balades et animations pour petits et grands sur les oiseaux, les insectes, les amphibiens et les reptiles.',
  ['Oiseaux', 'Insectes', 'Amphibiens'],
);
const val = ProtoGuide(
  'Val Fortina',
  'Val',
  'assets/prototype/guide-photo-val.jpg',
  'Installée au cœur de Brocéliande. Balades en français et en anglais sur l\'usage traditionnel des plantes, la botanique et les écosystèmes.',
  ['Usages des plantes', 'Botanique', 'Brocéliande'],
);
const protoGuides = [vera, valentin, val];

class ProtoBalade extends MockRamble {
  const ProtoBalade({
    required super.title,
    required super.date,
    required super.time,
    required super.place,
    required this.g,
    required super.photo,
    required super.fromPrice,
    required super.remaining,
    required super.capacity,
    required this.day,
    required this.weekday,
    required this.month,
    required this.area,
    this.weekend = false,
    this.family = true,
  }) : super(guide: '');
  final ProtoGuide g;
  final String day, weekday, month, area;
  final bool weekend, family;

  @override
  String get guide => g.name;
}

const protoBalades = [
  ProtoBalade(
    title: 'Initiation à la cueillette des champignons',
    date: 'Sam. 5 déc.',
    day: '5',
    weekday: 'sam.',
    month: 'Décembre 2026',
    time: '14h00 · 2h30',
    place: 'Forêt de Brocéliande, Paimpont',
    area: 'Brocéliande',
    g: vera,
    photo: 'assets/prototype/IMG_20231015_201111-1024x768.jpg',
    fromPrice: 15,
    remaining: 3,
    capacity: 10,
    weekend: true,
  ),
  ProtoBalade(
    title: 'Les oiseaux de l\'hiver',
    date: 'Dim. 6 déc.',
    day: '6',
    weekday: 'dim.',
    month: 'Décembre 2026',
    time: '9h30 · 2h',
    place: 'Parc des Gayeulles, Rennes',
    area: 'Rennes',
    g: valentin,
    photo: 'assets/prototype/antipode-mai-25-1024x768.jpg',
    fromPrice: 15,
    remaining: 6,
    capacity: 10,
    weekend: true,
  ),
  ProtoBalade(
    title: 'Balade au crépuscule',
    date: 'Ven. 11 déc.',
    day: '11',
    weekday: 'ven.',
    month: 'Décembre 2026',
    time: '17h00 · 2h',
    place: 'Étang de Paimpont',
    area: 'Brocéliande',
    g: val,
    photo: 'assets/prototype/Etang-Paimpont-au-crepuscule--1024x768.jpg',
    fromPrice: 20,
    remaining: 0,
    capacity: 8,
    family: false,
  ),
  ProtoBalade(
    title: 'Les petits fruits du bocage',
    date: 'Sam. 12 déc.',
    day: '12',
    weekday: 'sam.',
    month: 'Décembre 2026',
    time: '10h00 · 2h',
    place: 'Poligné',
    area: 'Rennes',
    g: val,
    photo: 'assets/prototype/19-mai-poligne-plantes-com-1024x768.jpeg',
    fromPrice: 15,
    remaining: 8,
    capacity: 10,
  ),
  ProtoBalade(
    title: 'Les vrais monstres de la nuit',
    date: 'Ven. 18 déc.',
    day: '18',
    weekday: 'ven.',
    month: 'Décembre 2026',
    time: '18h00 · 1h30',
    place: 'Parc des Gayeulles, Rennes',
    area: 'Rennes',
    g: valentin,
    photo: 'assets/prototype/IMG-20260704-WA0012-1024x768.jpg',
    fromPrice: 15,
    remaining: 5,
    capacity: 10,
  ),
  ProtoBalade(
    title: 'Entre chien et loup',
    date: 'Sam. 9 janv.',
    day: '9',
    weekday: 'sam.',
    month: 'Janvier 2027',
    time: '16h30 · 2h',
    place: 'Concoret',
    area: 'Brocéliande',
    g: val,
    photo: 'assets/prototype/broceliande-foret.jpg',
    fromPrice: 20,
    remaining: 7,
    capacity: 8,
    family: false,
  ),
];

/// Avis Google repris du site (coquilles corrigées).
const protoReviews = [
  ('Stefania P.', 'Excellente cueillette de champignons, une véritable immersion dans la forêt de Brocéliande ! Vera est passionnée et connaît parfaitement les champignons : ses explications sont claires et captivantes. Je recommande vivement !'),
  ('Maéva C.', 'Une sortie découverte des oiseaux migrateurs très enrichissante en compagnie de notre guide Valentin, très pédagogue et très agréable à écouter car on le sent passionné. Je reviendrai !'),
  ('Daheron F.', 'Balade d\'initiation à la cueillette des champignons très agréable, que ce soit pour nous ou pour les enfants. Très instructif ! Un grand merci.'),
  ('Emmanuelle B.', 'J\'ai passé un très bon moment, très intéressant. Vera est une personne passionnée qui transmet son savoir avec intelligence et bienveillance. J\'en referai !'),
  ('Clotilde P.', 'Une super après-midi en forêt de Brocéliande, et un régal le soir avec la poêlée de champignons !'),
];

const protoValues = [
  ('La vulgarisation', 'pour que le lien qu\'on crée avec la nature soit accessible à tous.'),
  ('L\'observation et la curiosité', 'pour regarder de plus près et poser des questions sur ce que l\'on voit et ressent.'),
  ('La vision systémique', 'qui élargit notre conscience du monde et de notre société.'),
  ('L\'humilité et l\'authenticité', 'pour une transmission des savoirs humaine et inspirante.'),
  ('La bienveillance', 'pour que tout le monde se sente à l\'aise et en sécurité dans le groupe.'),
  ('L\'amusement', 'pour montrer que plein de solutions existent et sont possibles !'),
];

const protoGenesis =
    'L\'idée du projet est née d\'une frustration : comment se fait-il que des écologistes militants n\'aient pas de connaissances scientifiques sur l\'écologie, et qu\'à l\'inverse, des écologues qui étudient scientifiquement l\'écologie ne soient pas militants ? J\'ai décidé de prendre le meilleur des deux camps et de créer l\'EcoLogique, pour transmettre mes connaissances par un moyen passionnant et convivial : la balade nature.';

const protoGoodToKnow = [
  ('Dès 6 ans', 'Moins de 6 ans gratuits, avec un adulte'),
  ('8 à 10 personnes', 'Des petits groupes'),
  ('1h30 à 2h', 'Les sorties découverte'),
  ('Rennes et Brocéliande', 'Gayeulles, canal, Paimpont, Concoret'),
];

/// La photo G4 retenue pour le bandeau d'accueil.
const heroG4 = 'assets/prototype/balade-sensorielle-gayeulles-25-1024x768.jpg';
