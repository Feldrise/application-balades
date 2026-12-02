// PROTOTYPE — throwaway (branche proto/accueil-navigation).
// C · Les guides d'abord : l'accueil vend des personnes (histoire de Vera, chaque guide avec sa prochaine balade),
// puis avis et bon cadeau en grand. Barre haute avec un bouton « Réserver » toujours visible et un tiroir à droite ;
// sur mobile, une barre d'appel collante en bas apparaît une fois le bandeau passé.
import 'package:balade/prototype/accueil/accueil_data.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeC extends StatelessWidget {
  const HomeC({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.depth == 0 && n.metrics.axis == Axis.vertical) homeScroll.value = n.metrics.pixels;
        return false;
      },
      child: ListView(
        children: [
          hero(context),
          section(context, 'Notre histoire', _story(context)),
          section(
            context,
            'Choisissez votre guide',
            Column(children: [for (final g in protoGuides) Padding(padding: const EdgeInsets.only(bottom: 20), child: _GuideWithNext(g))]),
            intro: 'Chacun sa spécialité, chacun sa façon de raconter le vivant.',
          ),
          section(context, 'Ils en parlent', reviewsStrip(context)),
          Padding(padding: const EdgeInsets.only(top: 48), child: Centered(maxWidth: 900, child: _bigGift(context))),
          section(context, 'Bon à savoir', goodToKnow(context)),
          section(context, 'Nos valeurs', valuesList(context)),
          footer(context),
          SizedBox(height: wide ? 90 : 170),
        ],
      ),
    );
  }

  Widget _story(BuildContext context) {
    final wide = isWide(context);
    final quote = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('« $protoGenesis »', style: c.bodyFont(wide ? 18 : 16, style: FontStyle.italic)),
        const SizedBox(height: 14),
        Row(
          children: [
            guidePortrait(vera, size: 44),
            const SizedBox(width: 10),
            Text('Vera, fondatrice', style: c.uiFont(15)),
          ],
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 8, 0),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 20), child: quote)),
          if (wide) c.illustration(1, height: 260),
        ],
      ),
    );
  }

  Widget _bigGift(BuildContext context) {
    final wide = isWide(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Transform.rotate(angle: -0.06, child: ticket.sticker('À OFFRIR')),
        const SizedBox(height: 12),
        Text.rich(TextSpan(style: c.titleFont(wide ? 32 : 26, weight: FontWeight.w900), children: [
          const TextSpan(text: 'Le cadeau qui fait '),
          TextSpan(text: 'sortir', style: c.titleFont(wide ? 32 : 26, weight: FontWeight.w900).copyWith(background: Paint()..color = Pdf.yellow)),
        ])),
        const SizedBox(height: 10),
        Text('Un bon cadeau du montant de votre choix, valable 12 mois sur toutes nos balades, quel que soit le guide. Reçu en PDF, prêt à imprimer.', style: c.bodyFont(15, color: muted)),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [tappable(c.ctaButton('Offrir une balade', icon: Icons.card_giftcard), () => context.go('/bon-cadeau')), oval('dès 15 €', width: 110)],
        ),
      ],
    );
    return DashedBorder(
      color: Pdf.shadow,
      radius: 20,
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 22, 12, 0),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 22), child: text)),
                  for (final i in [0, 2]) c.illustration(i, height: 200),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [text, Row(mainAxisAlignment: MainAxisAlignment.end, children: [for (final i in [0, 2]) c.illustration(i, height: 130)])],
              ),
      ),
    );
  }
}

class _GuideWithNext extends StatelessWidget {
  const _GuideWithNext(this.g);
  final ProtoGuide g;

  @override
  Widget build(BuildContext context) {
    final wide = isWide(context);
    final next = protoBalades.firstWhere((b) => b.g == g && !b.full);
    final count = protoBalades.where((b) => b.g == g).length;
    final body = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(g.name, style: c.titleFont(22)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final t in g.topics) c.badge(t, BadgeKind.places)]),
          const SizedBox(height: 10),
          Text(g.pitch, style: c.bodyFont(14.5, color: muted)),
          const SizedBox(height: 14),
          Text('SA PROCHAINE BALADE', style: c.uiFont(11.5, spacing: 0.8, color: muted)),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(color: pageBg, borderRadius: BorderRadius.circular(12)),
            clipBehavior: Clip.antiAlias,
            child: Row(
              children: [
                SizedBox(width: 72, height: 72, child: photo(next.photo)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(next.title, style: c.titleFont(15), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        Text('${next.date} · ${next.place}', style: c.bodyFont(12.5, color: muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
                Padding(padding: const EdgeInsets.only(right: 10), child: Text('${next.fromPrice} €', style: c.uiFont(17, weight: FontWeight.w900, color: Pdf.shadow))),
              ],
            ),
          ),
          const SizedBox(height: 10),
          link('Les $count balades de ${g.firstName}', () => context.go('/balades')),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x1a0b2a10), blurRadius: 18, offset: Offset(0, 6))]),
      clipBehavior: Clip.antiAlias,
      child: wide
          ? IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(width: 300, child: photo(g.photo)), Expanded(child: body)]))
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [SizedBox(height: 260, child: photo(g.photo)), body]),
    );
  }
}

/// Barre haute C : bouton « Réserver » toujours visible ; tiroir à droite sur mobile.
class NavC extends ConsumerWidget {
  const NavC({super.key, required this.path, required this.openDrawer});
  final String path;
  final VoidCallback openDrawer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = isWide(context);
    return topBarFrame(
      height: wide ? 72 : 60,
      child: Centered(
        maxWidth: 1200,
        padding: wide ? 32 : 8,
        child: Row(
          children: [
            const SizedBox(width: 8),
            tappable(pdfLogoImage(height: wide ? 38 : 30), () => context.go('/')),
            if (wide) ...[
              const SizedBox(width: 28),
              desktopLink(context, navBalades, path),
              desktopLink(context, navGift, path),
              desktopLink(context, navReservations, path),
            ],
            const Spacer(),
            if (wide) ...[
              tappable(Row(children: [const Icon(Icons.hiking, size: 18, color: muted), const SizedBox(width: 6), Text(managementLabel(ref), style: c.uiFont(14, color: muted))]), () => context.go('/admin')),
              const SizedBox(width: 20),
              tappable(c.ctaButton('Réserver une balade'), () => context.go('/balades')),
            ] else ...[
              tappable(_smallCta('Réserver'), () => context.go('/balades')),
              IconButton(icon: const Icon(Icons.menu, color: ink, size: 28), tooltip: 'Menu', onPressed: openDrawer),
            ],
          ],
        ),
      ),
    );
  }
}

Widget _smallCta(String label) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  decoration: BoxDecoration(
    color: Pdf.yellow,
    borderRadius: BorderRadius.circular(10),
    border: Border.all(color: ink, width: 2),
    boxShadow: const [BoxShadow(color: Pdf.shadow, offset: Offset(3, 3))],
  ),
  child: Text(label, style: c.uiFont(14, color: ink)),
);

/// Tiroir droit C.
class DrawerC extends ConsumerWidget {
  const DrawerC({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void go(String route) {
      Navigator.of(context).pop();
      context.go(route);
    }

    Widget entry(NavEntry e) {
      final on = isOn(path, e.route);
      return ListTile(
        leading: Icon(e.icon, color: Pdf.darkGreen),
        title: Text(e.label, style: c.uiFont(17, color: on ? Pdf.shadow : ink)),
        selected: on,
        selectedTileColor: const Color(0xffe2f5e4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: () => go(e.route),
      );
    }

    return Drawer(
      backgroundColor: Colors.white,
      width: 300,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12), child: Align(alignment: Alignment.centerLeft, child: pdfLogoImage(height: 34))),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: filet(32)),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  entry(const NavEntry('Accueil', '/', Icons.home_outlined)),
                  entry(navBalades),
                  entry(navGift),
                  entry(navReservations),
                  const Divider(color: lineColor, height: 32),
                  entry(NavEntry(managementLabel(ref), '/admin', Icons.hiking)),
                  if (isSignedIn(ref))
                    ListTile(
                      leading: const Icon(Icons.logout, color: muted),
                      title: Text('Se déconnecter', style: c.uiFont(15, color: muted)),
                      onTap: () async {
                        await signOut(ref);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    )
                  else
                    entry(const NavEntry('Se connecter', '/connexion', Icons.login)),
                ],
              ),
            ),
            Align(alignment: Alignment.bottomRight, child: c.illustration(0, height: 150)),
          ],
        ),
      ),
    );
  }
}

/// Barre d'appel collante C, sur l'accueil mobile, une fois le bandeau passé.
class StickyCtaC extends StatelessWidget {
  const StickyCtaC({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: homeScroll,
    builder: (context, offset, _) => AnimatedSlide(
      offset: offset > 420 ? Offset.zero : const Offset(0, 1.5),
      duration: const Duration(milliseconds: 200),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: lineColor)), boxShadow: [BoxShadow(color: Color(0x220b2a10), blurRadius: 16)]),
        child: Row(
          children: [
            Expanded(child: tappable(c.ctaButton('Voir les balades'), () => context.go('/balades'))),
            const SizedBox(width: 12),
            tappable(
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: Pdf.shadow, width: 1.5)),
                child: const Icon(Icons.card_giftcard, color: Pdf.shadow),
              ),
              () => context.go('/bon-cadeau'),
            ),
          ],
        ),
      ),
    ),
  );
}
