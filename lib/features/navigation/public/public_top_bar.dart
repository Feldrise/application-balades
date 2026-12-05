import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/call_to_action_button.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/public_links.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The white top bar of the public site, with the 3 px hairline in the accent green, aligned on the grid.
/// On desktop: the logo, « Balades » and « Mes réservations », then « Vous êtes guide ? » and the compact yellow
/// « Offrir un bon cadeau ». On a phone: the logo and a burger opening the [PublicMenu]. [path] marks the current page.
class PublicTopBar extends ConsumerWidget {
  const PublicTopBar({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!PublicLayout.isWide(context)) {
      return _BarFrame(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.only(left: 20, right: 8),
          child: Row(
            children: [
              _HomeLogo(height: 32),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.menu, color: Charte.ink, size: 28),
                tooltip: 'Menu',
                onPressed: () => PublicMenu.open(context, path: path),
              ),
            ],
          ),
        ),
      );
    }

    final muted = Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: Charte.muted);
    return _BarFrame(
      height: 80,
      child: PublicGrid(
        child: Row(
          children: [
            _HomeLogo(height: 42),
            const SizedBox(width: 36),
            _BarLink(label: 'Balades', route: '/balades', path: path),
            _BarLink(label: 'Mes réservations', route: '/mes-reservations', path: path),
            const Spacer(),
            Flexible(
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Charte.muted, textStyle: muted),
                onPressed: () => context.go(espaceGuideRoute),
                child: Text(isAdministrator(ref) ? 'Administration' : 'Vous êtes guide ?', maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ),
            const SizedBox(width: 16),
            CallToActionButton.compact(label: 'Offrir un bon cadeau', icon: Icons.card_giftcard, onPressed: () => context.go('/bon-cadeau')),
          ],
        ),
      ),
    );
  }
}

class _BarFrame extends StatelessWidget {
  const _BarFrame({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Charte.surface,
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Charte.accentTop, width: 3)),
        ),
        child: child,
      ),
    );
  }
}

class _HomeLogo extends StatelessWidget {
  const _HomeLogo({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Accueil',
      child: FocusRing(
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          onTap: () => context.go('/'),
          child: AppLogo(height: height),
        ),
      ),
    );
  }
}

/// A flat link of the desktop bar; the current page is marked by a short line in the accent gradient.
class _BarLink extends StatelessWidget {
  const _BarLink({required this.label, required this.route, required this.path});

  final String label;
  final String route;
  final String path;

  @override
  Widget build(BuildContext context) {
    final current = isInSection(path, route);
    final style = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(fontWeight: current ? FontWeight.w800 : FontWeight.w600, color: current ? Charte.shadowGreen : Charte.ink);
    return Semantics(
      container: true,
      selected: current,
      child: FocusRing(
        borderRadius: BorderRadius.circular(6),
        gap: -6,
        child: InkWell(
          onTap: () => context.go(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 7),
                Text(label, style: style),
                const SizedBox(height: 4),
                current ? const AccentRule(width: 20, height: 3) : const SizedBox(height: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The full screen menu of a phone: the entries in large (Lato 900, 32 px, no icons), the yellow « Offrir un bon
/// cadeau », then, anchored at the bottom, in small the Espace guide, signing in or out and the contact; the creator at the bottom
/// right, beside them.
class PublicMenu extends ConsumerWidget {
  const PublicMenu({super.key, required this.path, required this.go});

  final String path;

  /// The width of the creator at the bottom right, kept clear by the small links.
  static const _creatorWidth = 128.0;

  /// Closes the menu and opens a route.
  final ValueChanged<String> go;

  static Future<void> open(BuildContext context, {required String path}) => showGeneralDialog(
    context: context,
    barrierLabel: 'Menu',
    transitionDuration: const Duration(milliseconds: 200),
    pageBuilder: (dialogContext, _, _) => PublicMenu(
      path: path,
      go: (route) {
        Navigator.of(dialogContext).pop();
        context.go(route);
      },
    ),
    transitionBuilder: (_, animation, _, child) => FadeTransition(opacity: animation, child: child),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final small = text.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w600);

    Widget entry(String label, String route) {
      final current = isInSection(path, route);
      return Semantics(
        container: true,
        selected: current,
        child: FocusRing(
          child: InkWell(
            onTap: () => go(route),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Flexible(
                    child: Text(label, style: text.displaySmall?.copyWith(color: current ? Charte.shadowGreen : Charte.ink)),
                  ),
                  if (current) ...[
                    const SizedBox(width: 12),
                    Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(gradient: Charte.accentGradient, shape: BoxShape.circle),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    // A 48 px target, the text centred in it
    Widget smallLink(String label, VoidCallback onTap, {Color color = Charte.muted}) => FocusRing(
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(label, style: small?.copyWith(color: color))],
          ),
        ),
      ),
    );

    return Material(
      color: Charte.surface,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _BarFrame(
              height: 60,
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 8),
                child: Row(
                  children: [
                    const AppLogo(height: 32),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Charte.ink, size: 28),
                      tooltip: 'Fermer le menu',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    right: -10,
                    bottom: 0,
                    child: ExcludeSemantics(child: Image.asset('assets/illustrations/creatrice.webp', width: _creatorWidth, height: 200)),
                  ),
                  CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              entry('Accueil', '/'),
                              entry('Les balades', '/balades'),
                              entry('Mes réservations', '/mes-reservations'),
                              const SizedBox(height: 24),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: CallToActionButton(label: 'Offrir un bon cadeau', icon: Icons.card_giftcard, onPressed: () => go('/bon-cadeau')),
                              ),
                              const SizedBox(height: 36),
                              const Spacer(),
                              // At the bottom, left of the creator
                              Padding(
                                padding: const EdgeInsets.only(right: _creatorWidth - 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    smallLink(espaceGuideLabel(ref), () => go(espaceGuideRoute), color: Charte.shadowGreen),
                                    if (isSignedIn(ref))
                                      smallLink('Se déconnecter', () {
                                        final authentication = ref.read(authenticationProvider.notifier);
                                        Navigator.of(context).pop();
                                        authentication.logout();
                                      })
                                    else
                                      smallLink('Se connecter', () => go('/connexion')),
                                    smallLink(contactEmail, writeToContact),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
