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

class ChartForet2 extends ChartForet {
  final _ticket = ChartTicket();

  @override
  String get name => 'A2 · Forêt + Ticket';
  @override
  String get pitch => 'A, avec un bandeau où le texte passe avant la photo, et la conversion de B : bouton jaune, ovale du prix, « À OFFRIR ». Photo du bandeau : touche la pastille rose.';

  @override
  List<Swatch> get palette => const [
    Swatch('Vert ombre', Pdf.shadow, 'Boutons, liens, texte d\'accent'),
    Swatch('Jaune', Pdf.yellow, 'Boutons d\'appel (réserver, offrir), badge « plus que 3 places »'),
    Swatch('Vert logo', Pdf.logoGreen, 'Ovale du prix, filets, jamais de texte'),
    Swatch('Vert foncé', Pdf.darkGreen, 'Icônes'),
    Swatch('Rouge', Pdf.red, 'Étiquette « À OFFRIR », « OFFERT ! »'),
    Swatch('Rouge foncé', Color(0xffb3000c), 'Complet, erreurs', derived: true),
    Swatch('Rose', Pdf.pink, 'Fond du badge « complet »'),
    Swatch('Encre', Color(0xff1c2a1e), 'Texte'),
    Swatch('Fond', Color(0xfff6f8f4), 'Fond de page'),
  ];

  @override
  Widget ctaButton(String label, {IconData? icon}) => _ticket.chunky(label, bg: Pdf.yellow, fg: Pdf.ink, shadow: Pdf.shadow, icon: icon);

  int _photoIndex(BuildContext context) {
    final raw = int.tryParse(GoRouterState.of(context).uri.queryParameters['photo'] ?? '') ?? 1;
    return (raw - 1).clamp(0, heroCandidates.length - 1);
  }

  Widget _photoPicker(BuildContext context, int index) => GestureDetector(
    onTap: () => context.go('/prototype/charte?variant=A2&photo=${(index + 1) % heroCandidates.length + 1}'),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xff111827), borderRadius: BorderRadius.circular(99), border: Border.all(color: const Color(0xfff472b6), width: 2)),
      child: Text(
        'Photo ${index + 1}/${heroCandidates.length} · ${heroCandidates[index].$2}  ›',
        style: GoogleFonts.robotoMono(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600),
      ),
    ),
  );

  Widget _heroText({required bool wide}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(width: 40, height: 4, color: Pdf.logoGreen),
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
    final index = _photoIndex(context);
    final asset = heroCandidates[index].$1;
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
                    Positioned(left: 12, top: 12, child: _photoPicker(context, index)),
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
        Positioned(left: 12, top: 12, child: _photoPicker(context, index)),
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
            Positioned(right: 10, bottom: -26, child: _ticket.priceOval('${r.fromPrice} €', caption: 'DÈS')),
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
                _ticket.priceOval('40 €', width: 104),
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
