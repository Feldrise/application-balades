// PROTOTYPE — throwaway (branche proto/charte-graphique).
// A2 · Forêt + Ticket : la charte A, avec un bandeau d'accueil où le texte passe avant la photo, et les éléments
// de conversion de B (bouton jaune à ombre portée, montant dans l'ovale du logo, étiquette « À OFFRIR »).
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'chartes.dart';

/// Photos candidates pour le bandeau d'accueil, à faire défiler avec ?photo=.
const heroCandidates = [
  ('assets/prototype/13465-768x1024.jpg', 'G9 · Marcheurs de dos en forêt'),
  ('assets/prototype/IMG-20260704-WA0012-1024x768.jpg', 'G2 · Nez au sol en sous-bois'),
  ('assets/prototype/balade-sensorielle-gayeulles-25-1024x768.jpg', 'G4 · Cercle aux Gayeulles'),
  ('assets/prototype/balade-EcoLogique-mai-24-4.jpeg-1024x768.jpg', 'G6 · Autour d\'une souche'),
  ('assets/prototype/antipode-mai-25-1024x768.jpg', 'G5 · Le guide montre un arbre'),
  ('assets/prototype/19-mai-poligne-plantes-com-1024x768.jpeg', 'G7 · Pause dans la prairie'),
  ('assets/prototype/Etang-Paimpont-au-crepuscule--1024x768.jpg', 'L1 · Étang de Paimpont au crépuscule'),
  ('assets/prototype/IMG_7815-1024x683.jpg', 'L6 · Prairie fleurie'),
];

/// Paramètres de l'URL du prototype, posés par la page-spécimen.
Map<String, String> protoParams = const {};

/// Teintes candidates pour le vert d'accent (ovale du prix, filets), à faire défiler avec ?vert=.
/// Mesuré sur logo.png : l'ovale va de #12B515 en haut à #1ED45A en bas.
final greenCandidates = <(String, Color, Gradient?)>[
  ('Vert logo uni #13BE22 (PDF)', Pdf.logoGreen, null),
  ('Dégradé mesuré sur le logo #12B515 → #1ED45A', const Color(0xff12b515), const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xff12b515), Color(0xff1ed45a)])),
  ('Dégradé assombri #17A823 → #0B8019', const Color(0xff11941e), const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xff17a823), Color(0xff0b8019)])),
  ('Uni posé #0F9F1E', const Color(0xff0f9f1e), null),
  ('Vert foncé uni #0E8C19 (PDF)', Pdf.darkGreen, null),
];

/// Retenus : photo G4 (n° 3), vert 2 (dégradé mesuré sur le logo).
const _chosen = {'photo': 3, 'vert': 2};

int _param(String name, int count) => ((int.tryParse(protoParams[name] ?? '') ?? _chosen[name] ?? 1) - 1).clamp(0, count - 1);

class ChartForet2 extends ChartForet {
  final _ticket = ChartTicket();

  @override
  String get name => 'A2 · Forêt + Ticket';
  @override
  String get pitch => 'A, avec un bandeau où le texte passe avant la photo, et la conversion de B : bouton jaune, ovale du prix, « À OFFRIR ». Photo du bandeau : touche la pastille rose.';

  @override
  List<Swatch> get palette => [
    Swatch('Vert d\'accent', accent, 'Ovale du prix, filets, jamais de texte (choix ?vert=)', derived: true),
    const Swatch('Vert ombre', Pdf.shadow, 'Boutons, liens, texte d\'accent'),
    const Swatch('Jaune', Pdf.yellow, 'Boutons d\'appel (réserver, offrir), badge « plus que 3 places »'),
    const Swatch('Vert logo', Pdf.logoGreen, 'Vert du PDF, remplacé par le vert d\'accent ci-dessus'),
    const Swatch('Vert foncé', Pdf.darkGreen, 'Icônes'),
    const Swatch('Rouge', Pdf.red, 'Étiquette « À OFFRIR », « OFFERT ! »'),
    const Swatch('Rouge foncé', Color(0xffb3000c), 'Complet, erreurs', derived: true),
    const Swatch('Rose', Pdf.pink, 'Fond du badge « complet »'),
    const Swatch('Encre', Color(0xff1c2a1e), 'Texte'),
    const Swatch('Fond', Color(0xfff6f8f4), 'Fond de page'),
  ];

  int get _greenIndex => _param('vert', greenCandidates.length);
  Color get accent => greenCandidates[_greenIndex].$2;
  Gradient? get accentGradient => greenCandidates[_greenIndex].$3;

  String _url({int? photo, int? vert}) =>
      '/prototype/charte?variant=A2&photo=${(photo ?? _param('photo', heroCandidates.length)) + 1}&vert=${(vert ?? _greenIndex) + 1}';

  Widget _chip(BuildContext context, String text, String target) => GestureDetector(
    onTap: () => context.go(target),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xff111827), borderRadius: BorderRadius.circular(99), border: Border.all(color: const Color(0xfff472b6), width: 2)),
      child: Text('$text  ›', style: GoogleFonts.robotoMono(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
    ),
  );

  Widget _pickers(BuildContext context) {
    final p = _param('photo', heroCandidates.length);
    final v = _greenIndex;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _chip(context, 'Photo ${p + 1}/${heroCandidates.length} · ${heroCandidates[p].$2}', _url(photo: (p + 1) % heroCandidates.length)),
        const SizedBox(height: 6),
        _chip(context, 'Vert ${v + 1}/${greenCandidates.length} · ${greenCandidates[v].$1}', _url(vert: (v + 1) % greenCandidates.length)),
      ],
    );
  }

  Widget _oval(String amount, {double width = 92, String? caption}) => _ticket.priceOval(amount, width: width, caption: caption, color: accent, gradient: accentGradient);

  Widget _filet(double width) => Container(width: width, height: 4, decoration: BoxDecoration(color: accent, gradient: accentGradient, borderRadius: BorderRadius.circular(2)));

  @override
  Widget appBar(BuildContext context) => Container(
    decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: accent, width: 3))),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(children: [pdfLogoImage(height: 30), const Spacer(), Icon(Icons.menu, color: ink)]),
  );

  @override
  Widget sectionTitle(String text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [Text(text, style: titleFont(22)), const SizedBox(height: 6), _filet(32)],
  );

  @override
  Widget ctaButton(String label, {IconData? icon}) => _ticket.chunky(label, bg: Pdf.yellow, fg: Pdf.ink, shadow: Pdf.shadow, icon: icon);

  Widget _heroText({required bool wide}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _filet(40),
      const SizedBox(height: 12),
      Text('Sortez observer le vivant, près de chez vous', style: titleFont(wide ? 44 : 30, weight: FontWeight.w900)),
      const SizedBox(height: 10),
      Text('Balades nature avec des guides passionnés, à Rennes et en Brocéliande.', style: bodyFont(wide ? 18 : 16, color: muted)),
    ],
  );

  Widget _heroButtons() => Wrap(
    spacing: 14,
    runSpacing: 14,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [ctaButton('Voir les balades'), secondaryButton('Offrir une balade', icon: Icons.card_giftcard)],
  );

  @override
  Widget hero(BuildContext context, {required bool wide}) {
    final asset = heroCandidates[_param('photo', heroCandidates.length)].$1;
    if (wide) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 8),
        child: SizedBox(
          height: 440,
          child: Row(
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(padding: const EdgeInsets.only(right: 150), child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [_heroText(wide: true), const SizedBox(height: 28), _heroButtons()])),
                    Positioned(right: 0, bottom: 0, child: illustration(1, height: 230)),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    photo(asset, radius: BorderRadius.circular(24)),
                    Positioned(left: 12, top: 12, child: _pickers(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Stack(
      children: [
        SizedBox(height: 250, width: double.infinity, child: photo(asset)),
        Positioned(left: 12, top: 12, child: _pickers(context)),
        Container(
          margin: const EdgeInsets.fromLTRB(12, 200, 12, 0),
          padding: const EdgeInsets.fromLTRB(20, 20, 12, 22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [BoxShadow(color: Color(0x220b2a10), blurRadius: 20, offset: Offset(0, 6))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heroText(wide: false),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [ctaButton('Voir les balades'), const SizedBox(height: 14), secondaryButton('Offrir une balade', icon: Icons.card_giftcard)])),
                  illustration(1, height: 130),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget rambleCard(MockRamble r) => Container(
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 18, offset: Offset(0, 6))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AspectRatio(aspectRatio: 16 / 10, child: photo(r.photo, radius: const BorderRadius.vertical(top: Radius.circular(16)))),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Text(r.date.toUpperCase(), style: uiFont(12, weight: FontWeight.w900, color: Pdf.shadow, spacing: 0.5)),
              ),
            ),
            Positioned(right: 10, bottom: -26, child: _oval('${r.fromPrice} €', caption: 'DÈS')),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(right: 90), child: Text(r.title, style: titleFont(18))),
              const SizedBox(height: 8),
              meta(Icons.schedule, r.time),
              meta(Icons.place_outlined, r.place),
              meta(Icons.person_outline, 'Avec ${r.guide}'),
              const SizedBox(height: 12),
              badge(r.full ? 'Complet · liste d\'attente' : 'Plus que ${r.remaining} places', r.full ? BadgeKind.full : BadgeKind.few),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget giftBlock(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text.rich(TextSpan(style: titleFont(24), children: [
                const TextSpan(text: 'Offrez un '),
                TextSpan(text: 'bon cadeau', style: titleFont(24).copyWith(background: Paint()..color = Pdf.yellow)),
              ])),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                _oval('40 €', width: 104),
                const SizedBox(height: 4),
                Transform.rotate(angle: 0.15, child: _ticket.sticker('À OFFRIR')),
              ],
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Un montant au choix, valable 12 mois sur toutes nos balades.', style: bodyFont(15)),
                  const SizedBox(height: 18),
                  ctaButton('Offrir une balade', icon: Icons.card_giftcard),
                ],
              ),
            ),
            illustration(2, height: 120),
          ],
        ),
      ],
    ),
  );
}
