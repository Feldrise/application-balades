// PROTOTYPE — throwaway (branche proto/accueil-navigation). Briques communes aux trois variantes, dans la charte A2.
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/permission_provider.dart';
import 'package:balade/prototype/accueil/accueil_data.dart';
import 'package:balade/prototype/charte/chart_foret2.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final c = ChartForet2();
final ticket = ChartTicket();

const ink = Color(0xff1c2a1e);
const muted = Color(0xff56665a);
const pageBg = Color(0xfff6f8f4);
const lineColor = Color(0xffd5dfd6);

const wideBreakpoint = 900.0;
bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= wideBreakpoint;

/// Défilement de la page d'accueil, pour la barre d'appel collante de la variante C.
final homeScroll = ValueNotifier<double>(0);

Widget oval(String amount, {double width = 92, String? caption}) =>
    ticket.priceOval(amount, width: width, caption: caption, color: c.accent, gradient: c.accentGradient);

Widget filet(double width) =>
    Container(width: width, height: 4, decoration: BoxDecoration(color: c.accent, gradient: c.accentGradient, borderRadius: BorderRadius.circular(2)));

/// Contenu centré, 1120 px max sur desktop.
class Centered extends StatelessWidget {
  const Centered({super.key, required this.child, this.maxWidth = 1120, this.padding = 16});
  final Widget child;
  final double maxWidth, padding;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(padding: EdgeInsets.symmetric(horizontal: padding), child: child),
    ),
  );
}

Widget section(BuildContext context, String title, Widget child, {Widget? trailing, String? intro, EdgeInsets padding = const EdgeInsets.only(top: 48)}) => Padding(
  padding: padding,
  child: Centered(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: c.sectionTitle(title)), ?trailing]),
        if (intro != null) ...[const SizedBox(height: 10), Text(intro, style: c.bodyFont(15, color: muted))],
        const SizedBox(height: 18),
        child,
      ],
    ),
  ),
);

Widget link(String label, VoidCallback onTap) => InkWell(
  onTap: onTap,
  child: Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text('$label →', style: c.uiFont(15, color: Pdf.shadow).copyWith(decoration: TextDecoration.underline, decorationColor: Pdf.shadow)),
  ),
);

Widget tappable(Widget child, VoidCallback onTap) => MouseRegion(cursor: SystemMouseCursors.click, child: GestureDetector(onTap: onTap, child: child));

// --- Bandeau d'accueil retenu dans la charte : photo G4 chevauchée par une carte de texte.
Widget hero(BuildContext context, {double photoHeight = 250, bool compact = false}) {
  final wide = isWide(context);
  Widget text() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      filet(40),
      const SizedBox(height: 12),
      Text('Sortez observer le vivant, près de chez vous', style: c.titleFont(wide ? 44 : (compact ? 26 : 30), weight: FontWeight.w900)),
      const SizedBox(height: 10),
      Text('Balades nature avec des guides passionnés, à Rennes et en Brocéliande.', style: c.bodyFont(wide ? 18 : 16, color: muted)),
    ],
  );
  Widget buttons() => Wrap(
    spacing: 14,
    runSpacing: 14,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      tappable(c.ctaButton('Voir les balades'), () => context.go('/balades')),
      tappable(c.secondaryButton('Offrir une balade', icon: Icons.card_giftcard), () => context.go('/bon-cadeau')),
    ],
  );
  if (wide) {
    return Centered(
      maxWidth: 1200,
      padding: 32,
      child: Padding(
        padding: const EdgeInsets.only(top: 40),
        child: SizedBox(
          height: compact ? 340 : 440,
          child: Row(
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 150),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [text(), if (!compact) ...[const SizedBox(height: 28), buttons()]]),
                    ),
                    Positioned(right: 0, bottom: 0, child: c.illustration(1, height: compact ? 180 : 230)),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              Expanded(child: photo(heroG4, radius: BorderRadius.circular(24))),
            ],
          ),
        ),
      ),
    );
  }
  return Stack(
    children: [
      SizedBox(height: photoHeight, width: double.infinity, child: photo(heroG4)),
      Container(
        margin: EdgeInsets.fromLTRB(12, photoHeight - 50, 12, 0),
        padding: const EdgeInsets.fromLTRB(20, 20, 12, 22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Color(0x220b2a10), blurRadius: 20, offset: Offset(0, 6))],
        ),
        child: compact
            ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [Expanded(child: text()), c.illustration(1, height: 110)])
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  text(),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            tappable(c.ctaButton('Voir les balades'), () => context.go('/balades')),
                            const SizedBox(height: 14),
                            tappable(c.secondaryButton('Offrir une balade', icon: Icons.card_giftcard), () => context.go('/bon-cadeau')),
                          ],
                        ),
                      ),
                      c.illustration(1, height: 130),
                    ],
                  ),
                ],
              ),
      ),
    ],
  );
}

// --- Cartes de balade : défilement horizontal sur mobile, trois colonnes sur desktop.
Widget balladeCards(BuildContext context, List<ProtoBalade> balades) {
  if (isWide(context)) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, b) in balades.take(3).indexed) ...[
          if (i > 0) const SizedBox(width: 20),
          Expanded(child: c.rambleCard(b)),
        ],
      ],
    );
  }
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, b) in balades.indexed) ...[if (i > 0) const SizedBox(width: 14), SizedBox(width: 290, child: c.rambleCard(b))],
      ],
    ),
  );
}

// --- Avis Google
Widget stars({double size = 16}) => Row(mainAxisSize: MainAxisSize.min, children: List.generate(5, (_) => Icon(Icons.star_rounded, size: size, color: Pdf.yellow)));

Widget reviewCard((String, String) r, {double width = 290}) => Container(
  width: width,
  padding: const EdgeInsets.all(18),
  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: lineColor)),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      stars(),
      const SizedBox(height: 10),
      Text('« ${r.$2} »', style: c.bodyFont(15)),
      const SizedBox(height: 12),
      Text('${r.$1} · avis Google', style: c.uiFont(13, color: muted)),
    ],
  ),
);

Widget reviewsStrip(BuildContext context) => SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  clipBehavior: Clip.none,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [for (final (i, r) in protoReviews.indexed) ...[if (i > 0) const SizedBox(width: 14), reviewCard(r, width: isWide(context) ? 340 : 290)]],
  ),
);

// --- Guides
Widget guidePortrait(ProtoGuide g, {double size = 56}) => ClipOval(child: SizedBox(width: size, height: size, child: photo(g.photo)));

Widget guideCard(BuildContext context, ProtoGuide g) => Container(
  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 18, offset: Offset(0, 6))]),
  clipBehavior: Clip.antiAlias,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AspectRatio(aspectRatio: 4 / 3, child: photo(g.photo, fit: BoxFit.cover)),
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(g.name, style: c.titleFont(19)),
            const SizedBox(height: 6),
            Text(g.pitch, style: c.bodyFont(14, color: muted)),
          ],
        ),
      ),
    ],
  ),
);

Widget guidesGrid(BuildContext context) {
  if (isWide(context)) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final (i, g) in protoGuides.indexed) ...[if (i > 0) const SizedBox(width: 20), Expanded(child: guideCard(context, g))]],
    );
  }
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final (i, g) in protoGuides.indexed) ...[if (i > 0) const SizedBox(width: 14), SizedBox(width: 260, child: guideCard(context, g))]],
    ),
  );
}

// --- Bon à savoir
const _goodIcons = [Icons.child_care, Icons.groups_outlined, Icons.schedule, Icons.place_outlined];

Widget goodToKnow(BuildContext context) => Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [
    for (final (i, (title, sub)) in protoGoodToKnow.indexed)
      SizedBox(
        width: isWide(context) ? 250 : (MediaQuery.sizeOf(context).width - 44) / 2,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: lineColor)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_goodIcons[i], color: Pdf.darkGreen),
              const SizedBox(height: 8),
              Text(title, style: c.uiFont(15, weight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(sub, style: c.bodyFont(13, color: muted)),
            ],
          ),
        ),
      ),
  ],
);

// --- Valeurs
Widget valuesList(BuildContext context) {
  final wide = isWide(context);
  return Wrap(
    spacing: 24,
    runSpacing: 16,
    children: [
      for (final (name, text) in protoValues)
        SizedBox(
          width: wide ? 340 : double.infinity,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 6), child: Container(width: 10, height: 10, decoration: BoxDecoration(gradient: c.accentGradient, shape: BoxShape.circle))),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '$name, ', style: c.uiFont(15.5, weight: FontWeight.w800)),
                  TextSpan(text: text, style: c.bodyFont(15, color: muted)),
                ])),
              ),
            ],
          ),
        ),
    ],
  );
}

// --- Pied de page
Widget footer(BuildContext context) {
  final wide = isWide(context);
  final cols = [
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        pdfLogoImage(height: 40),
        const SizedBox(height: 12),
        Text('Guides nature indépendants, à Rennes et en Brocéliande.', style: c.bodyFont(14, color: muted)),
      ],
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Une sortie pour votre groupe ?', style: c.uiFont(15, weight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text('Balades, ateliers et conférences sur devis : école, entreprise, centre de loisirs…', style: c.bodyFont(14, color: muted)),
        const SizedBox(height: 6),
        Text('contact@baladeecologique.com', style: c.uiFont(14, color: Pdf.shadow)),
      ],
    ),
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, route) in [('Toutes les balades', '/balades'), ('Offrir un bon cadeau', '/bon-cadeau'), ('Solde d\'un bon cadeau', '/bon-cadeau/solde'), ('Mes réservations', '/mes-reservations'), ('Espace guide', '/admin')])
          tappable(Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Text(label, style: c.uiFont(14, color: Pdf.shadow))), () => context.go(route)),
        const SizedBox(height: 6),
        Text('Instagram · Facebook · baladeecologique.com', style: c.bodyFont(13, color: muted)),
      ],
    ),
  ];
  return Container(
    margin: const EdgeInsets.only(top: 56),
    decoration: BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: c.accent, width: 3))),
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Centered(
      child: wide
          ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (i, col) in cols.indexed) ...[if (i > 0) const SizedBox(width: 40), Expanded(child: col)]])
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final (i, col) in cols.indexed) ...[if (i > 0) const SizedBox(height: 24), col]]),
    ),
  );
}

// --- Navigation : entrées et compte, comme la navigation actuelle.
class NavEntry {
  const NavEntry(this.label, this.route, this.icon);
  final String label, route;
  final IconData icon;
}

const navBalades = NavEntry('Balades', '/balades', Icons.nature_people_outlined);
const navGift = NavEntry('Offrir un bon cadeau', '/bon-cadeau', Icons.card_giftcard);
const navReservations = NavEntry('Mes réservations', '/mes-reservations', Icons.calendar_today_outlined);

bool isOn(String path, String route) => path == route || path.startsWith('$route/');

/// L'entrée vers l'espace de gestion : « Administration » pour un admin, « Espace guide » sinon.
String managementLabel(WidgetRef ref) => (ref.watch(permissionProvider)?.isAdmin() ?? false) ? 'Administration' : 'Espace guide';
bool isSignedIn(WidgetRef ref) => ref.watch(authenticationProvider) != null;
bool canManage(WidgetRef ref) => ref.watch(permissionProvider)?.canAccessAdminArea() ?? false;

Future<void> signOut(WidgetRef ref) => ref.read(authenticationProvider.notifier).logout();

/// Barre du haut de la charte A2 : blanche, filet vert d'accent en bas.
Widget topBarFrame({required Widget child, double height = 60}) => Container(
  height: height,
  decoration: BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: c.accent, width: 3))),
  child: child,
);

Widget desktopLink(BuildContext context, NavEntry e, String path) {
  final on = isOn(path, e.route);
  return tappable(
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(e.label, style: c.uiFont(15.5, color: on ? Pdf.shadow : ink)),
          const SizedBox(height: 4),
          on ? filet(24) : const SizedBox(height: 4),
        ],
      ),
    ),
    () => context.go(e.route),
  );
}
