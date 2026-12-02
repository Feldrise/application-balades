// PROTOTYPE — throwaway (branche proto/charte-graphique).
// Quatre chartes dessinées à partir du PDF du bon cadeau, rendues sur la même page-spécimen :
// la page reste fixe (les mises en page sont l'objet des tickets suivants), la charte change tout le reste :
// rôles des couleurs, typographie, formes, composants, traitement des illustrations, motifs.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'chart_foret2.dart';

// ---------------------------------------------------------------------------------------------------------------------
// Couleurs du PDF du bon cadeau (api-gift-pdf/pkg/giftvouchers/pdf.go)
abstract final class Pdf {
  static const logoGreen = Color(0xff13be22);
  static const darkGreen = Color(0xff0e8c19);
  static const shadow = Color(0xff0b6d14);
  static const yellow = Color(0xffffcb00);
  static const red = Color(0xffff1515);
  static const pink = Color(0xffffbab6);
  static const cyan = Color(0xff37dbff);
  static const codeFill = Color(0xfffff6d6);
  static const ink = Color(0xff141414);
  static const text = Color(0xff3a3a3a);
  static const grey = Color(0xff6e6e6e);
}

double contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

String hex(Color c) => '#${(c.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class Swatch {
  const Swatch(this.name, this.color, this.role, {this.derived = false});
  final String name;
  final Color color;
  final String role;

  /// Couleur absente du PDF, dérivée pour tenir un contraste.
  final bool derived;
}

// ---------------------------------------------------------------------------------------------------------------------
// Données fictives

class MockRamble {
  const MockRamble({
    required this.title,
    required this.date,
    required this.time,
    required this.place,
    required this.guide,
    required this.photo,
    required this.fromPrice,
    required this.remaining,
    required this.capacity,
  });
  final String title, date, time, place, guide, photo;
  final int fromPrice, remaining, capacity;
  bool get full => remaining <= 0;
}

const mushrooms = MockRamble(
  title: 'Initiation à la cueillette des champignons',
  date: 'Sam. 17 oct.',
  time: '14h00 · 2h30',
  place: 'Forêt de Brocéliande, Paimpont',
  guide: 'Vera Lorenzetti',
  photo: 'assets/prototype/IMG_20231015_201111-1024x768.jpg',
  fromPrice: 15,
  remaining: 3,
  capacity: 10,
);

const dusk = MockRamble(
  title: 'Balade au crépuscule',
  date: 'Ven. 23 oct.',
  time: '18h30 · 2h',
  place: 'Étang de Paimpont',
  guide: 'Val Fortina',
  photo: 'assets/prototype/broceliande-foret.jpg',
  fromPrice: 20,
  remaining: 0,
  capacity: 8,
);

const heroPhoto = 'assets/prototype/boel-5-juillet-25-1024x768.jpg';
const portraitPhoto = 'assets/prototype/13465-768x1024.jpg';
/// 0 : l'homme aux jumelles, 1 : la créatrice (fille à la tresse, personnage principal), 2 : la femme au panier.
const guides = ['assets/prototype/guide-binoculars.png', 'assets/prototype/guide-child.png', 'assets/prototype/guide-basket.png'];
const pdfLogo = 'assets/prototype/logo.png';

enum BadgeKind { places, few, full, confirmed }

// ---------------------------------------------------------------------------------------------------------------------
// Charte : les jetons et les composants. Les variantes surchargent ce qui les distingue.

abstract class Charte {
  String get name;
  String get pitch;

  Color get background;
  Color get surface => Colors.white;
  Color get ink;
  Color get muted;
  Color get primary;
  Color get border;
  List<Swatch> get palette;

  // Typographie : titres en Lato, texte en Lora (Notes de la carte), sauf variante qui teste l'inverse.
  TextStyle titleFont(double size, {FontWeight weight = FontWeight.w800, Color? color}) =>
      GoogleFonts.lato(fontSize: size, fontWeight: weight, color: color ?? ink, height: 1.15);
  TextStyle bodyFont(double size, {FontWeight weight = FontWeight.w400, Color? color, FontStyle? style}) =>
      GoogleFonts.lora(fontSize: size, fontWeight: weight, color: color ?? ink, height: 1.5, fontStyle: style);
  TextStyle uiFont(double size, {FontWeight weight = FontWeight.w700, Color? color, double spacing = 0}) =>
      GoogleFonts.lato(fontSize: size, fontWeight: weight, color: color ?? ink, letterSpacing: spacing, height: 1.2);

  String titleCase(String s) => s;

  /// L'échelle typographique, mobile : nom, style, exemple.
  List<(String, TextStyle, String)> get typeScale => [
    ('Display 32', titleFont(32, weight: FontWeight.w900), titleCase('Sortez observer le vivant')),
    ('Titre 1 · 26', titleFont(26), titleCase('Nos prochaines balades')),
    ('Titre 2 · 20', titleFont(20), titleCase('Bon à savoir')),
    ('Titre carte · 17', titleFont(17), 'Initiation à la cueillette des champignons'),
    ('Texte · 16', bodyFont(16), 'Rencontrez la biodiversité (extra)ordinaire qui vous entoure, même juste à côté de chez vous.'),
    ('Petit · 14', bodyFont(14, color: muted), 'Prévoyez des chaussures adaptées à la météo.'),
    ('Libellé · 12', uiFont(12, spacing: 0.6, color: muted), 'PLACES RESTANTES'),
  ];

  double get radius => 8;

  // --- Structure
  Widget appBar(BuildContext context);
  Widget hero(BuildContext context, {required bool wide});

  Widget sectionTitle(String text) => Text(titleCase(text), style: titleFont(22));

  // --- Boutons
  Widget primaryButton(String label, {IconData? icon, bool enabled = true});

  /// Bouton d'appel à la conversion (réserver, offrir) ; le bouton principal par défaut.
  Widget ctaButton(String label, {IconData? icon}) => primaryButton(label, icon: icon);
  Widget secondaryButton(String label, {IconData? icon});
  Widget textButton(String label) => Text(label, style: uiFont(15, color: primary).copyWith(decoration: TextDecoration.underline, decorationColor: primary));

  // --- Badges
  Widget badge(String text, BadgeKind kind);

  // --- Carte balade
  Widget rambleCard(MockRamble r);

  // --- Champs
  Widget field(String label, {String? value, String? error, bool focused = false, String? hint}) {
    final color = error != null ? errorColor : (focused ? primary : border);
    final b = OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide(color: color, width: focused || error != null ? 2 : fieldBorderWidth));
    return InputDecorator(
      isFocused: focused,
      isEmpty: value == null,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: uiFont(15, weight: FontWeight.w400, color: muted),
        floatingLabelStyle: uiFont(14, color: error != null ? errorColor : (focused ? primary : muted)),
        hintText: hint,
        errorText: error,
        errorStyle: uiFont(13, weight: FontWeight.w600, color: errorColor),
        filled: true,
        fillColor: fieldFill,
        enabledBorder: b,
        focusedBorder: b,
        errorBorder: b,
        focusedErrorBorder: b,
        border: b,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      ),
      child: value == null ? null : Text(value, style: bodyFont(16)),
    );
  }

  double get fieldBorderWidth => 1;
  Color get fieldFill => surface;
  Color get errorColor => const Color(0xffb3000c);

  // --- Illustrations
  /// Le traitement retenu par la charte, pour le personnage n° [i].
  Widget illustration(int i, {double height = 140});

  // --- Bloc bon cadeau
  Widget giftBlock(BuildContext context);

  // --- Fond de page
  Widget pageBackground(Widget child) => ColoredBox(color: background, child: child);
}

// ---------------------------------------------------------------------------------------------------------------------
// Briques communes

Widget photo(String asset, {double? height, double? width, BorderRadius? radius, BoxFit fit = BoxFit.cover}) => ClipRRect(
  borderRadius: radius ?? BorderRadius.zero,
  child: Image.asset(asset, height: height, width: width, fit: fit),
);

/// Illustration noir et blanc, telle quelle ou teintée.
Widget lineArt(int i, {double height = 140, Color? tint}) {
  final img = Image.asset(guides[i], height: height, fit: BoxFit.contain);
  if (tint == null) return img;
  return ColorFiltered(colorFilter: ColorFilter.mode(tint, BlendMode.srcIn), child: img);
}

/// Illustration posée sur une pastille de couleur.
Widget onPastille(int i, Color color, {double size = 140}) => SizedBox(
  width: size,
  height: size,
  child: Stack(
    clipBehavior: Clip.none,
    alignment: Alignment.bottomCenter,
    children: [
      Positioned(bottom: 0, child: Container(width: size, height: size * 0.82, decoration: BoxDecoration(color: color, shape: BoxShape.circle))),
      Positioned(bottom: 2, child: lineArt(i, height: size * 1.02)),
    ],
  ),
);

class Disc extends StatelessWidget {
  const Disc(this.color, this.size, {super.key});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Texte avec une ombre décalée, comme le montant du bon cadeau.
Widget shadowedText(String text, TextStyle style, Color shadow, {double offset = 2}) => Text(
  text,
  style: style.copyWith(shadows: [Shadow(color: shadow, offset: Offset(offset, offset))]),
);

/// Bordure pointillée (ligne de découpe, case du code).
class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.child, required this.color, this.radius = 8, this.width = 1.5, this.dash = 6, this.gap = 4});
  final Widget child;
  final Color color;
  final double radius, width, dash, gap;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedPainter(color, radius, width, dash, gap),
    child: child,
  );
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.color, this.radius, this.width, this.dash, this.gap);
  final Color color;
  final double radius, width, dash, gap;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(width / 2));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedPainter old) => old.color != color;
}

Widget pdfLogoImage({double height = 34}) => Image.asset(pdfLogo, height: height, fit: BoxFit.contain);

// =====================================================================================================================
// 0 · Actuelle : la charte en production (vert Material #006d41), pour comparer.

class ChartActuelle extends Charte {
  @override
  String get name => '0 · Actuelle';
  @override
  String get pitch => 'La charte en production : vert Material #006d41, barre vert sombre, coins 6 px. Pour comparer.';
  @override
  Color get background => const Color(0xfff4f7f5);
  @override
  Color get ink => const Color(0xff17201b);
  @override
  Color get muted => const Color(0xff637068);
  @override
  Color get primary => const Color(0xff006d41);
  @override
  Color get border => const Color(0xffe0e6e2);
  @override
  double get radius => 6;
  @override
  List<Swatch> get palette => const [
    Swatch('Vert', Color(0xff006d41), 'Boutons, liens'),
    Swatch('Vert sombre', Color(0xff00341d), 'Barre de navigation'),
    Swatch('Menthe', Color(0xffdff2e7), 'Fonds légers'),
    Swatch('Texte', Color(0xff17201b), 'Texte'),
  ];

  @override
  Widget appBar(BuildContext context) => Container(
    color: const Color(0xff00341d),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        const Icon(Icons.menu, color: Colors.white),
        const SizedBox(width: 12),
        Text('Balades', style: uiFont(18, color: Colors.white)),
      ],
    ),
  );

  @override
  Widget hero(BuildContext context, {required bool wide}) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Balades', style: titleFont(26)),
        const SizedBox(height: 4),
        Text('Découvrez nos prochaines balades', style: bodyFont(15, color: muted)),
      ],
    ),
  );

  @override
  Widget primaryButton(String label, {IconData? icon, bool enabled = true}) => FilledButton.icon(
    onPressed: enabled ? () {} : null,
    icon: icon == null ? null : Icon(icon, size: 18),
    label: Text(label),
    style: FilledButton.styleFrom(
      backgroundColor: primary,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: uiFont(14),
    ),
  );

  @override
  Widget secondaryButton(String label, {IconData? icon}) => OutlinedButton.icon(
    onPressed: () {},
    icon: icon == null ? null : Icon(icon, size: 18),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      foregroundColor: primary,
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      textStyle: uiFont(14),
    ),
  );

  @override
  Widget badge(String text, BadgeKind kind) {
    final color = switch (kind) {
      BadgeKind.full => Colors.orange,
      BadgeKind.few => Colors.orange,
      _ => Colors.green,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.4))),
      child: Text(text, style: uiFont(12, weight: FontWeight.w600, color: color.shade800)),
    );
  }

  @override
  Widget rambleCard(MockRamble r) => Container(
    decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xffbecabf), width: 0.5)),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        photo(r.photo, height: 150, width: double.infinity),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title, style: titleFont(17, weight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text('${r.date} · ${r.time}', style: bodyFont(13, color: muted)),
              Text(r.place, style: bodyFont(13, color: muted)),
              const SizedBox(height: 8),
              Row(children: [badge(r.full ? 'Complet' : '${r.remaining} places', r.full ? BadgeKind.full : BadgeKind.places), const Spacer(), Text('${r.fromPrice} €', style: uiFont(15))]),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget illustration(int i, {double height = 140}) => lineArt(i, height: height);

  @override
  Widget giftBlock(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(6), border: Border.all(color: border)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Bon cadeau', style: titleFont(18, weight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text('Offrez une balade : un montant valable 12 mois sur toutes les balades avec paiement en ligne.', style: bodyFont(14)),
        const SizedBox(height: 12),
        primaryButton('Acheter un bon cadeau'),
      ],
    ),
  );
}

// =====================================================================================================================
// A · Forêt : sobre. Vert ombre #0B6D14 porte le texte et les boutons, le vert vif et le jaune ne sont que des accents.

class ChartForet extends Charte {
  @override
  String get name => 'A · Forêt';
  @override
  String get pitch => 'Sobre. Le vert ombre porte boutons et liens ; vert vif et jaune en simples accents. Photos en vedette, illustrations telles quelles.';
  @override
  Color get background => const Color(0xfff6f8f4);
  @override
  Color get ink => const Color(0xff1c2a1e);
  @override
  Color get muted => const Color(0xff56665a);
  @override
  Color get primary => Pdf.shadow;
  @override
  Color get border => const Color(0xffd5dfd6);
  @override
  double get radius => 12;

  @override
  List<Swatch> get palette => const [
    Swatch('Vert ombre', Pdf.shadow, 'Boutons, liens, texte d\'accent'),
    Swatch('Vert foncé', Pdf.darkGreen, 'Survol, icônes'),
    Swatch('Vert logo', Pdf.logoGreen, 'Filets, puces, jamais de texte'),
    Swatch('Jaune', Pdf.yellow, 'Badge « plus que 3 places », surlignage'),
    Swatch('Rouge foncé', Color(0xffb3000c), 'Complet, erreurs', derived: true),
    Swatch('Rose', Pdf.pink, 'Fond du badge « complet »'),
    Swatch('Encre', Color(0xff1c2a1e), 'Texte'),
    Swatch('Fond', Color(0xfff6f8f4), 'Fond de page'),
  ];

  @override
  Widget appBar(BuildContext context) => Container(
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: Pdf.logoGreen, width: 3)),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(children: [pdfLogoImage(height: 30), const Spacer(), Icon(Icons.menu, color: ink)]),
  );

  @override
  Widget hero(BuildContext context, {required bool wide}) => SizedBox(
    height: wide ? 420 : 460,
    child: Stack(
      fit: StackFit.expand,
      children: [
        photo(heroPhoto),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xcc0b2a10)], stops: [0.25, 1]),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(width: 40, height: 4, color: Pdf.logoGreen),
              const SizedBox(height: 12),
              Text('Sortez observer le vivant, près de chez vous', style: titleFont(wide ? 42 : 32, weight: FontWeight.w900, color: Colors.white)),
              const SizedBox(height: 10),
              Text('Balades nature avec des guides passionnés, à Rennes et en Brocéliande.', style: bodyFont(16, color: Colors.white)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  filled('Voir les balades', bg: Colors.white, fg: Pdf.shadow),
                  outlined('Offrir une balade', fg: Colors.white, icon: Icons.card_giftcard),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget sectionTitle(String text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(text, style: titleFont(22)),
      const SizedBox(height: 6),
      Container(width: 32, height: 4, decoration: BoxDecoration(color: Pdf.logoGreen, borderRadius: BorderRadius.circular(2))),
    ],
  );

  Widget filled(String label, {required Color bg, required Color fg, IconData? icon, bool enabled = true}) => FilledButton.icon(
    onPressed: enabled ? () {} : null,
    icon: icon == null ? null : Icon(icon, size: 18),
    label: Text(label),
    style: FilledButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      disabledBackgroundColor: const Color(0xffe3e8e4),
      disabledForegroundColor: const Color(0xff8a968c),
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: uiFont(16),
    ),
  );

  Widget outlined(String label, {required Color fg, IconData? icon}) => OutlinedButton.icon(
    onPressed: () {},
    icon: icon == null ? null : Icon(icon, size: 18),
    label: Text(label),
    style: OutlinedButton.styleFrom(
      foregroundColor: fg,
      side: BorderSide(color: fg, width: 1.5),
      minimumSize: const Size(0, 52),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: uiFont(16),
    ),
  );

  @override
  Widget primaryButton(String label, {IconData? icon, bool enabled = true}) => filled(label, bg: Pdf.shadow, fg: Colors.white, icon: icon, enabled: enabled);

  @override
  Widget secondaryButton(String label, {IconData? icon}) => outlined(label, fg: Pdf.shadow, icon: icon);

  @override
  Widget badge(String text, BadgeKind kind) {
    final (bg, fg) = switch (kind) {
      BadgeKind.places => (const Color(0xffe2f5e4), Pdf.shadow),
      BadgeKind.few => (Pdf.yellow, Pdf.ink),
      BadgeKind.full => (const Color(0xffffe4e2), const Color(0xffb3000c)),
      BadgeKind.confirmed => (Pdf.shadow, Colors.white),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(text, style: uiFont(12.5, color: fg)),
    );
  }

  @override
  Widget rambleCard(MockRamble r) => Container(
    decoration: BoxDecoration(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 18, offset: Offset(0, 6))],
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            AspectRatio(aspectRatio: 16 / 10, child: photo(r.photo)),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                child: Text(r.date.toUpperCase(), style: uiFont(12, weight: FontWeight.w900, color: Pdf.shadow, spacing: 0.5)),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title, style: titleFont(18)),
              const SizedBox(height: 8),
              meta(Icons.schedule, r.time),
              meta(Icons.place_outlined, r.place),
              meta(Icons.person_outline, 'Avec ${r.guide}'),
              const SizedBox(height: 12),
              Row(
                children: [
                  badge(r.full ? 'Complet · liste d\'attente' : 'Plus que ${r.remaining} places', r.full ? BadgeKind.full : BadgeKind.few),
                  const Spacer(),
                  Text.rich(TextSpan(children: [
                    TextSpan(text: 'dès ', style: bodyFont(13, color: muted)),
                    TextSpan(text: '${r.fromPrice} €', style: uiFont(19, weight: FontWeight.w900, color: Pdf.shadow)),
                  ])),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget meta(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(children: [Icon(icon, size: 16, color: Pdf.darkGreen), const SizedBox(width: 6), Expanded(child: Text(text, style: bodyFont(14, color: muted)))]),
  );

  @override
  Widget illustration(int i, {double height = 140}) => lineArt(i, height: height);

  @override
  Widget giftBlock(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: border)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(TextSpan(style: titleFont(22), children: [
                const TextSpan(text: 'Offrez un '),
                TextSpan(text: 'bon cadeau', style: titleFont(22).copyWith(background: Paint()..color = Pdf.yellow)),
              ])),
              const SizedBox(height: 8),
              Text('Un montant au choix, valable 12 mois sur toutes nos balades.', style: bodyFont(15)),
              const SizedBox(height: 16),
              primaryButton('Offrir une balade', icon: Icons.card_giftcard),
            ],
          ),
        ),
        const SizedBox(width: 8),
        illustration(2, height: 150),
      ],
    ),
  );
}

// =====================================================================================================================
// B · Ticket : joyeuse, tirée du bon cadeau. Bouton jaune à ombre portée, cadres vert vif épais, pastilles de couleur,
// étiquettes rouges de travers, montant dans l'ovale vert du logo.

class ChartTicket extends Charte {
  @override
  String get name => 'B · Ticket';
  @override
  String get pitch => 'Joyeuse, calquée sur le bon cadeau : titres en capitales, bouton jaune à ombre portée, cadres vert vif, ovale du logo, étiquettes rouges, illustrations sur pastilles.';
  @override
  Color get background => Colors.white;
  @override
  Color get ink => Pdf.ink;
  @override
  Color get muted => const Color(0xff555555);
  @override
  Color get primary => Pdf.darkGreen;
  @override
  Color get border => Pdf.ink;
  @override
  double get radius => 14;
  @override
  double get fieldBorderWidth => 2;
  @override
  Color get fieldFill => Pdf.codeFill;

  @override
  String titleCase(String s) => s.toUpperCase();

  @override
  TextStyle titleFont(double size, {FontWeight weight = FontWeight.w900, Color? color}) =>
      GoogleFonts.lato(fontSize: size, fontWeight: FontWeight.w900, color: color ?? Pdf.darkGreen, height: 1.05);

  @override
  List<(String, TextStyle, String)> get typeScale => [
    ...super.typeScale.take(3),
    ('Titre carte · 17', titleFont(17, color: Pdf.ink).copyWith(height: 1.2), 'Initiation à la cueillette des champignons'),
    ...super.typeScale.skip(4),
  ];

  @override
  List<Swatch> get palette => const [
    Swatch('Jaune', Pdf.yellow, 'Bouton principal (texte encre)'),
    Swatch('Vert logo', Pdf.logoGreen, 'Cadres, ovale du prix, fonds de bandeau'),
    Swatch('Vert foncé', Pdf.darkGreen, 'Titres'),
    Swatch('Vert ombre', Pdf.shadow, 'Ombres portées'),
    Swatch('Rouge', Pdf.red, 'Étiquettes « complet », « offert ! »'),
    Swatch('Rose', Pdf.pink, 'Pastilles'),
    Swatch('Cyan', Pdf.cyan, 'Pastilles'),
    Swatch('Crème', Pdf.codeFill, 'Champs, encadrés'),
    Swatch('Encre', Pdf.ink, 'Texte, contours'),
  ];

  @override
  Widget appBar(BuildContext context) => Container(
    color: Colors.white,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
    child: Row(
      children: [
        pdfLogoImage(height: 34),
        const Spacer(),
        const Disc(Pdf.yellow, 10),
        const SizedBox(width: 4),
        const Disc(Pdf.pink, 10),
        const SizedBox(width: 4),
        const Disc(Pdf.cyan, 10),
        const SizedBox(width: 14),
        Icon(Icons.menu, color: ink, size: 28),
      ],
    ),
  );

  @override
  Widget hero(BuildContext context, {required bool wide}) => Container(
    color: Pdf.logoGreen,
    padding: EdgeInsets.fromLTRB(20, 28, 20, wide ? 40 : 28),
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(right: wide ? 40 : -6, top: wide ? 0 : 150, child: onPastille(1, Pdf.pink, size: wide ? 260 : 130)),
        const Positioned(right: 140, top: -10, child: Disc(Pdf.yellow, 16)),
        const Positioned(left: -8, bottom: 70, child: Disc(Pdf.cyan, 12)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(right: wide ? 340 : 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.rotate(angle: -0.08, child: sticker('NOUVEAU PROGRAMME')),
                  const SizedBox(height: 16),
                  shadowedText('SORTEZ OBSERVER LE VIVANT !', titleFont(wide ? 48 : 34, color: Pdf.yellow), Pdf.shadow, offset: 3),
                  const SizedBox(height: 12),
                  Text('Des balades nature avec des guides passionnés, à Rennes et en Brocéliande.', style: bodyFont(16, color: Colors.white, weight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            Wrap(spacing: 12, runSpacing: 12, children: [primaryButton('VOIR LES BALADES'), _whiteButton('OFFRIR UNE BALADE')]),
          ],
        ),
      ],
    ),
  );

  Widget sticker(String text, {Color fg = Pdf.red, Color bg = Colors.white}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    color: bg,
    child: Text(text, style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w900, color: fg)),
  );

  @override
  Widget sectionTitle(String text) => Row(
    children: [
      const Disc(Pdf.yellow, 14),
      const SizedBox(width: 10),
      Flexible(child: shadowedText(text.toUpperCase(), titleFont(22), const Color(0x33000000), offset: 1.5)),
    ],
  );

  Widget chunky(String label, {required Color bg, required Color fg, required Color shadow, IconData? icon, bool enabled = true}) => Opacity(
    opacity: enabled ? 1 : 0.4,
    child: Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Pdf.ink, width: 2),
        boxShadow: enabled ? [BoxShadow(color: shadow, offset: const Offset(4, 4))] : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: 8)],
          Text(label, style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w900, color: fg, letterSpacing: 0.4)),
        ],
      ),
    ),
  );

  Widget _whiteButton(String label) => chunky(label, bg: Colors.white, fg: Pdf.ink, shadow: Pdf.shadow);

  @override
  Widget primaryButton(String label, {IconData? icon, bool enabled = true}) => chunky(label.toUpperCase(), bg: Pdf.yellow, fg: Pdf.ink, shadow: Pdf.shadow, icon: icon, enabled: enabled);

  @override
  Widget secondaryButton(String label, {IconData? icon}) => chunky(label.toUpperCase(), bg: Colors.white, fg: Pdf.ink, shadow: Pdf.ink, icon: icon);

  @override
  Widget textButton(String label) => Text(label.toUpperCase(), style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w900, color: Pdf.darkGreen, decoration: TextDecoration.underline, decorationColor: Pdf.yellow, decorationThickness: 3));

  @override
  Widget badge(String text, BadgeKind kind) {
    final t = text.toUpperCase();
    return switch (kind) {
      BadgeKind.full => Transform.rotate(angle: -0.07, child: sticker(t, fg: Colors.white, bg: Pdf.red)),
      BadgeKind.few => Transform.rotate(angle: 0.05, child: Container(decoration: BoxDecoration(border: Border.all(color: Pdf.red, width: 2)), child: sticker(t))),
      BadgeKind.places => sticker(t, fg: Pdf.ink, bg: Pdf.codeFill),
      BadgeKind.confirmed => sticker(t, fg: Pdf.ink, bg: Pdf.logoGreen),
    };
  }

  /// Le montant dans l'ovale vert du logo, comme sur le talon du bon cadeau.
  Widget priceOval(String amount, {double width = 92, String? caption, Color color = Pdf.logoGreen, Gradient? gradient}) => Transform.rotate(
    angle: 0.07,
    child: Container(
      width: width,
      height: width * 0.64,
      decoration: BoxDecoration(color: color, gradient: gradient, borderRadius: const BorderRadius.all(Radius.elliptical(100, 64))),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (caption != null) Text(caption, style: GoogleFonts.lato(fontSize: width * 0.12, fontWeight: FontWeight.w900, color: Colors.white)),
          shadowedText(amount, GoogleFonts.lato(fontSize: width * 0.27, fontWeight: FontWeight.w900, color: Pdf.yellow, height: 1), Pdf.shadow, offset: 1.5),
        ],
      ),
    ),
  );

  @override
  Widget rambleCard(MockRamble r) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: Pdf.logoGreen, width: 4)),
    padding: const EdgeInsets.all(10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            AspectRatio(aspectRatio: 16 / 10, child: photo(r.photo, radius: BorderRadius.circular(14))),
            Positioned(right: -4, bottom: -22, child: priceOval('${r.fromPrice} €', caption: 'DÈS')),
            Positioned(left: 10, top: 10, child: sticker(r.date.toUpperCase(), fg: Pdf.ink, bg: Pdf.yellow)),
            if (r.full) Positioned(left: 10, bottom: 12, child: badge('Complet', BadgeKind.full)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 14, 90, 4),
          child: Text(r.title, style: titleFont(17, color: Pdf.ink).copyWith(height: 1.2)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${r.time} · ${r.place}', style: bodyFont(14, color: muted)),
              Text('Avec ${r.guide}', style: bodyFont(14, color: muted)),
              const SizedBox(height: 10),
              if (!r.full) badge('Plus que ${r.remaining} places !', BadgeKind.few) else badge('Liste d\'attente ouverte', BadgeKind.places),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget illustration(int i, {double height = 140}) => onPastille(i, [Pdf.pink, Pdf.cyan, Pdf.yellow][i % 3], size: height);

  @override
  Widget giftBlock(BuildContext context) => DashedBorder(
    color: Pdf.yellow,
    width: 3,
    radius: 18,
    dash: 10,
    gap: 6,
    child: Container(
      margin: const EdgeInsets.all(3),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Pdf.codeFill, borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: shadowedText('BON CADEAU', titleFont(30), const Color(0x33000000), offset: 1.5)),
              Column(
                children: [
                  priceOval('40 €', width: 110),
                  const SizedBox(height: 6),
                  Transform.rotate(angle: 0.15, child: sticker('À OFFRIR')),
                ],
              ),
            ],
          ),
          Text('Un montant au choix, valable 12 mois sur toutes nos balades.', style: bodyFont(15)),
          const SizedBox(height: 18),
          primaryButton('Offrir une balade', icon: Icons.card_giftcard),
        ],
      ),
    ),
  );
}

// =====================================================================================================================
// C · Carnet : papier crème, titres en Lora, peu de couleur, illustrations teintées vert ombre en grand,
// cadres pointillés, photos façon tirage, balades en liste.

class ChartCarnet extends Charte {
  @override
  String get name => 'C · Carnet';
  @override
  String get pitch => 'Carnet de terrain : papier crème, titres en Lora (inverse des Notes), illustrations teintées vert ombre, pointillés, photos en tirages, balades en liste.';
  @override
  Color get background => const Color(0xfffffaec);
  @override
  Color get surface => const Color(0xffffffff);
  @override
  Color get ink => const Color(0xff2a2a26);
  @override
  Color get muted => const Color(0xff66645a);
  @override
  Color get primary => Pdf.shadow;
  @override
  Color get border => const Color(0xffcfc8ae);
  @override
  double get radius => 4;
  @override
  Color get fieldFill => Colors.white;

  @override
  TextStyle titleFont(double size, {FontWeight weight = FontWeight.w700, Color? color}) =>
      GoogleFonts.lora(fontSize: size, fontWeight: FontWeight.w700, color: color ?? ink, height: 1.2);

  @override
  TextStyle bodyFont(double size, {FontWeight weight = FontWeight.w400, Color? color, FontStyle? style}) =>
      GoogleFonts.lato(fontSize: size, fontWeight: weight, color: color ?? ink, height: 1.55, fontStyle: style);

  @override
  List<Swatch> get palette => const [
    Swatch('Vert ombre', Pdf.shadow, 'Boutons, liens, illustrations'),
    Swatch('Encre', Color(0xff2a2a26), 'Texte, titres'),
    Swatch('Papier', Color(0xfffffaec), 'Fond de page'),
    Swatch('Crème', Pdf.codeFill, 'Encadrés'),
    Swatch('Jaune', Pdf.yellow, 'Surligneur'),
    Swatch('Rose', Pdf.pink, 'Puces'),
    Swatch('Cyan', Pdf.cyan, 'Puces'),
    Swatch('Rouge foncé', Color(0xffb3000c), 'Complet, erreurs', derived: true),
  ];

  @override
  Widget appBar(BuildContext context) => Container(
    decoration: BoxDecoration(color: background, border: Border(bottom: BorderSide(color: ink, width: 1))),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    child: Row(children: [pdfLogoImage(height: 28), const Spacer(), Text('Menu', style: uiFont(14, color: ink)), const SizedBox(width: 6), Icon(Icons.menu, color: ink)]),
  );

  Widget _marker(String text, TextStyle style) => Text.rich(TextSpan(text: text, style: style.copyWith(background: Paint()..color = Pdf.yellow.withValues(alpha: 0.75))));

  Widget _print(String asset, {double width = 220, double angle = -0.035, double aspect = 4 / 3}) => Transform.rotate(
    angle: angle,
    child: Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 26),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 4))]),
      child: AspectRatio(aspectRatio: aspect, child: photo(asset)),
    ),
  );

  @override
  Widget hero(BuildContext context, {required bool wide}) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
    child: Flex(
      direction: wide ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: wide ? 1 : 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Balades nature · Rennes & Brocéliande', style: bodyFont(14, color: Pdf.shadow, weight: FontWeight.w700, style: FontStyle.italic)),
              const SizedBox(height: 10),
              Text.rich(TextSpan(style: titleFont(wide ? 46 : 34), children: [
                const TextSpan(text: 'Sortez observer '),
                TextSpan(text: 'le vivant', style: titleFont(wide ? 46 : 34).copyWith(background: Paint()..color = Pdf.yellow.withValues(alpha: 0.75))),
                const TextSpan(text: ', près de chez vous.'),
              ])),
              const SizedBox(height: 12),
              Text('Des guides nature indépendants partagent avec vous la biodiversité (extra)ordinaire qui vous entoure.', style: bodyFont(16)),
              const SizedBox(height: 18),
              Wrap(spacing: 12, runSpacing: 12, children: [primaryButton('Voir les balades'), secondaryButton('Offrir une balade')]),
            ],
          ),
        ),
        SizedBox(width: wide ? 32 : 0, height: wide ? 0 : 24),
        SizedBox(
          height: wide ? 340 : 250,
          width: wide ? 420 : double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(left: wide ? 0 : 4, top: 0, child: _print(heroPhoto, width: wide ? 320 : 250)),
              Positioned(right: wide ? 0 : 0, bottom: wide ? -10 : -6, child: lineArt(1, height: wide ? 250 : 190, tint: Pdf.shadow)),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget sectionTitle(String text) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      const Disc(Pdf.cyan, 10),
      const SizedBox(width: 4),
      const Disc(Pdf.pink, 10),
      const SizedBox(width: 10),
      Flexible(child: Text(text, style: titleFont(24))),
    ],
  );

  @override
  Widget primaryButton(String label, {IconData? icon, bool enabled = true}) => FilledButton.icon(
    onPressed: enabled ? () {} : null,
    icon: icon == null ? null : Icon(icon, size: 18),
    label: Text(label.toUpperCase()),
    style: FilledButton.styleFrom(
      backgroundColor: Pdf.shadow,
      foregroundColor: Colors.white,
      disabledBackgroundColor: const Color(0xffe6e1cf),
      disabledForegroundColor: const Color(0xff8c8878),
      minimumSize: const Size(0, 50),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      textStyle: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.2),
    ),
  );

  @override
  Widget secondaryButton(String label, {IconData? icon}) => DashedBorder(
    color: Pdf.shadow,
    radius: 4,
    width: 1.5,
    child: Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 18, color: Pdf.shadow), const SizedBox(width: 8)],
          Text(label.toUpperCase(), style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 1.2, color: Pdf.shadow)),
        ],
      ),
    ),
  );

  @override
  Widget badge(String text, BadgeKind kind) {
    final dot = switch (kind) {
      BadgeKind.places => Pdf.logoGreen,
      BadgeKind.few => Pdf.yellow,
      BadgeKind.full => Pdf.red,
      BadgeKind.confirmed => Pdf.shadow,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Disc(dot, 10),
        const SizedBox(width: 6),
        Text(text, style: bodyFont(14, weight: FontWeight.w700, color: kind == BadgeKind.full ? errorColor : ink)),
      ],
    );
  }

  @override
  Widget rambleCard(MockRamble r) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: border))),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 58,
          child: Column(
            children: [
              Text(r.date.split(' ')[1], style: titleFont(30, color: Pdf.shadow)),
              Text(r.date.split(' ').last.toUpperCase(), style: uiFont(12, spacing: 1, color: Pdf.shadow)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(r.title, style: titleFont(18)),
              const SizedBox(height: 4),
              Text('${r.time} · ${r.place}', style: bodyFont(14, color: muted)),
              Text('avec ${r.guide}', style: bodyFont(14, color: muted, style: FontStyle.italic)),
              const SizedBox(height: 8),
              badge(r.full ? 'Complet, liste d\'attente' : '${r.remaining} places restantes', r.full ? BadgeKind.full : BadgeKind.few),
              const SizedBox(height: 4),
              Text('dès ${r.fromPrice} €', style: titleFont(16, color: Pdf.shadow)),
            ],
          ),
        ),
        const SizedBox(width: 10),
        _print(r.photo, width: 84, angle: 0.03, aspect: 1),
      ],
    ),
  );

  @override
  Widget field(String label, {String? value, String? error, bool focused = false, String? hint}) {
    final color = error != null ? errorColor : (focused ? Pdf.shadow : ink);
    final b = UnderlineInputBorder(borderSide: BorderSide(color: color, width: focused || error != null ? 2 : 1));
    return InputDecorator(
      isFocused: focused,
      isEmpty: value == null,
      decoration: InputDecoration(
        filled: false,
        labelText: label.toUpperCase(),
        labelStyle: uiFont(13, color: muted, spacing: 1),
        floatingLabelStyle: uiFont(13, color: color, spacing: 1),
        hintText: hint,
        errorText: error,
        errorStyle: uiFont(13, weight: FontWeight.w600, color: errorColor),
        enabledBorder: b,
        focusedBorder: b,
        errorBorder: b,
        focusedErrorBorder: b,
        border: b,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
      child: value == null ? null : Text(value, style: bodyFont(17)),
    );
  }

  @override
  Widget illustration(int i, {double height = 140}) => lineArt(i, height: height, tint: Pdf.shadow);

  @override
  Widget giftBlock(BuildContext context) => DashedBorder(
    color: ink,
    radius: 4,
    width: 1.2,
    child: Container(
      color: Pdf.codeFill.withValues(alpha: 0.6),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(Icons.content_cut, size: 16, color: muted), const SizedBox(width: 6), Text('à offrir', style: bodyFont(13, color: muted, style: FontStyle.italic))]),
          const SizedBox(height: 6),
          _marker('Le bon cadeau', titleFont(26)),
          const SizedBox(height: 8),
          Text('Mode d\'emploi, par nos guides :', style: bodyFont(15, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final (i, (color, step)) in [
            (Pdf.logoGreen, 'Choisissez un montant et offrez-le.'),
            (Pdf.cyan, 'Le bénéficiaire saisit le code en payant sa balade.'),
            (Pdf.red, 'Le solde sert pour une prochaine balade.'),
          ].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  lineArt(i, height: 64, tint: Pdf.shadow),
                  const SizedBox(width: 10),
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: Text('${i + 1}', style: uiFont(13, weight: FontWeight.w900, color: Colors.white)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(step, style: bodyFont(15))),
                ],
              ),
            ),
          const SizedBox(height: 6),
          primaryButton('Offrir une balade', icon: Icons.card_giftcard),
        ],
      ),
    ),
  );
}

final chartes = <Charte>[ChartActuelle(), ChartForet(), ChartForet2(), ChartTicket(), ChartCarnet()];
