// PROTOTYPE — throwaway (branche proto/accueil-navigation).
// A · Vitrine : une page d'accueil longue qui raconte (balades, bon cadeau, avis, guides, valeurs, bon à savoir),
// et une barre haute avec un burger qui ouvre un menu plein écran sur mobile.
import 'package:balade/prototype/accueil/accueil_data.dart';
import 'package:balade/prototype/accueil/accueil_kit.dart';
import 'package:balade/prototype/charte/chartes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class HomeA extends StatelessWidget {
  const HomeA({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      hero(context),
      Padding(padding: const EdgeInsets.only(top: 28), child: Centered(child: goodToKnow(context))),
      section(context, 'Les prochaines balades', balladeCards(context, protoBalades), trailing: isWide(context) ? link('Toutes les balades', () => context.go('/balades')) : null),
      if (!isWide(context)) Centered(child: link('Voir toutes les balades', () => context.go('/balades'))),
      Padding(padding: const EdgeInsets.only(top: 40), child: Centered(maxWidth: 720, child: c.giftBlock(context))),
      section(context, 'Ils en parlent', reviewsStrip(context)),
      section(context, 'Les guides', guidesGrid(context), intro: 'Des guides naturalistes indépendants, diplômés, qui partagent leur passion du vivant.'),
      section(
        context,
        'Nos valeurs',
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [Expanded(child: valuesList(context)), if (isWide(context)) c.illustration(0, height: 220)],
        ),
      ),
      footer(context),
      const SizedBox(height: 90),
    ],
  );
}

/// Barre haute A : liens à plat sur desktop, burger et menu plein écran sur mobile.
class NavA extends ConsumerWidget {
  const NavA({super.key, required this.path});
  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isWide(context)) {
      return topBarFrame(
        height: 72,
        child: Centered(
          maxWidth: 1200,
          padding: 32,
          child: Row(
            children: [
              tappable(pdfLogoImage(height: 38), () => context.go('/')),
              const SizedBox(width: 28),
              desktopLink(context, navBalades, path),
              desktopLink(context, navReservations, path),
              const Spacer(),
              tappable(Text(managementLabel(ref), style: c.uiFont(14, color: muted)), () => context.go('/admin')),
              const SizedBox(width: 20),
              tappable(c.ctaButton('Offrir un bon cadeau', icon: Icons.card_giftcard), () => context.go('/bon-cadeau')),
            ],
          ),
        ),
      );
    }
    return topBarFrame(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            const SizedBox(width: 8),
            tappable(pdfLogoImage(height: 32), () => context.go('/')),
            const Spacer(),
            IconButton(icon: const Icon(Icons.menu, color: ink, size: 28), tooltip: 'Menu', onPressed: () => _openMenu(context)),
          ],
        ),
      ),
    );
  }

  void _openMenu(BuildContext context) => showGeneralDialog(
    context: context,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, _, _) => _FullScreenMenu(path: path, go: (route) {
      Navigator.of(dialogContext).pop();
      context.go(route);
    }),
    transitionBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
  );
}

class _FullScreenMenu extends ConsumerWidget {
  const _FullScreenMenu({required this.path, required this.go});
  final String path;
  final ValueChanged<String> go;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Widget entry(NavEntry e) {
      final on = isOn(path, e.route);
      return InkWell(
        onTap: () => go(e.route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Icon(e.icon, color: Pdf.darkGreen, size: 26),
              const SizedBox(width: 16),
              Text(e.label, style: c.titleFont(24, color: on ? Pdf.shadow : ink)),
              if (on) ...[const SizedBox(width: 10), filet(20)],
            ],
          ),
        ),
      );
    }

    return Material(
      color: Colors.white,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            topBarFrame(
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  pdfLogoImage(height: 32),
                  const Spacer(),
                  IconButton(icon: const Icon(Icons.close, color: ink, size: 28), tooltip: 'Fermer', onPressed: () => Navigator.of(context).pop()),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  entry(const NavEntry('Accueil', '/', Icons.home_outlined)),
                  entry(navBalades),
                  entry(navReservations),
                  const SizedBox(height: 16),
                  Align(alignment: Alignment.centerLeft, child: tappable(c.ctaButton('Offrir un bon cadeau', icon: Icons.card_giftcard), () => go('/bon-cadeau'))),
                  const SizedBox(height: 28),
                  const Divider(color: lineColor),
                  const SizedBox(height: 8),
                  tappable(Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Vous êtes guide ? ${managementLabel(ref)}', style: c.uiFont(15, color: Pdf.shadow))), () => go('/admin')),
                  if (isSignedIn(ref))
                    tappable(
                      Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Se déconnecter', style: c.uiFont(15, color: muted))),
                      () async {
                        await signOut(ref);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    )
                  else
                    tappable(Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text('Se connecter', style: c.uiFont(15, color: muted))), () => go('/connexion')),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 0, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 24), child: Text('contact@baladeecologique.com', style: c.bodyFont(14, color: muted)))),
                  c.illustration(2, height: 150),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
