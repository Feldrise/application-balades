import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/public_links.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The white top bar of the public site, aligned on the grid. On desktop: the logo, « Balades » and « Mes
/// réservations », then « Vous êtes guide ? » and « Offrir un bon cadeau », in white: the yellow stays in the page. On a
/// phone: the logo and « Menu », which opens and closes the [PublicMenu] under the bar. [path] marks the current page.
class PublicTopBar extends ConsumerWidget {
  const PublicTopBar({super.key, required this.path, required this.menuOpen, required this.onMenu, this.menuFocus});

  final String path;
  final bool menuOpen;

  /// Opens the menu, or closes it.
  final VoidCallback onMenu;

  /// The focus of « Menu », where it comes back once the menu is closed.
  final FocusNode? menuFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!PublicLayout.isWide(context)) {
      return _BarFrame(
        height: 64,
        child: Row(
          children: [
            const _HomeLogo(height: 40),
            const Spacer(),
            MergeSemantics(
              child: Semantics(
                expanded: menuOpen,
                child: IconButton(
                  focusNode: menuFocus,
                  icon: Icon(menuOpen ? LucideIcons.x : LucideIcons.menu, color: Valeurs.couleurEncre, size: 24),
                  tooltip: 'Menu',
                  onPressed: onMenu,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final discreet = Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.2);
    return _BarFrame(
      height: 80,
      child: Row(
        children: [
          const _HomeLogo(height: 48),
          const SizedBox(width: Valeurs.espace32),
          _BarLink(label: 'Balades', route: '/balades', path: path),
          const SizedBox(width: Valeurs.espace24),
          _BarLink(label: 'Mes réservations', route: '/mes-reservations', path: path),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                style: TextButton.styleFrom(foregroundColor: Valeurs.couleurTexteSecond, textStyle: discreet),
                onPressed: () => context.go(espaceGuideRoute),
                child: Text(isAdministrator(ref) ? 'Administration' : 'Vous êtes guide ?', textAlign: TextAlign.right),
              ),
            ),
          ),
          const SizedBox(width: Valeurs.espace16),
          OutlinedButton(onPressed: () => context.go('/bon-cadeau'), child: const Text('Offrir un bon cadeau')),
        ],
      ),
    );
  }
}

class _BarFrame extends StatelessWidget {
  const _BarFrame({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Valeurs.couleurSurface,
    // Higher only for a large text, that takes a second line
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: PublicGrid(child: child),
    ),
  );
}

class _HomeLogo extends StatelessWidget {
  const _HomeLogo({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Accueil',
      child: FocusRing(
        child: InkWell(
          onTap: () => context.go('/'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(widthFactor: 1, child: AppLogo(height: height)),
          ),
        ),
      ),
    );
  }
}

/// A link of the desktop bar or of the menu, in bold; the page where one is gets a green line under it, and is told to
/// screen readers.
class _BarLink extends StatelessWidget {
  const _BarLink({required this.label, required this.route, required this.path, this.go, this.size});

  final String label;
  final String route;
  final String path;

  /// Opens [route]; the router does without it.
  final ValueChanged<String>? go;

  /// Larger in the menu of a phone.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final current = isInSection(path, route);
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(fontSize: size, height: 1.2, color: current ? Valeurs.couleurVert : Valeurs.couleurEncre);
    return Semantics(
      container: true,
      link: true,
      selected: current,
      child: FocusRing(
        gap: 0,
        child: InkWell(
          onTap: () => go == null ? context.go(route) : go!(route),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: Valeurs.espace8),
                    CleanBreaks(child: Text(label, style: style)),
                    const SizedBox(height: 5),
                    Container(height: 3, color: current ? Valeurs.couleurVert : null),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The menu of a phone, under the top bar: the pages in large, « Offrir un bon cadeau » in white, then the Espace guide,
/// signing in or out and the contact.
class PublicMenu extends ConsumerWidget {
  const PublicMenu({super.key, required this.path, required this.onClose});

  final String path;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final discreet = Theme.of(context).textTheme.bodySmall;
    void go(String route) {
      onClose();
      context.go(route);
    }

    Widget small(String label, VoidCallback onTap) => FocusRing(
      gap: 0,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            heightFactor: 1,
            child: Text(label, style: discreet),
          ),
        ),
      ),
    );
    Widget entry(String label, String route) => _BarLink(label: label, route: route, path: path, go: go, size: Valeurs.texte26);

    return Material(
      color: Valeurs.couleurSurface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Valeurs.espace16, Valeurs.espace16, Valeurs.espace16, Valeurs.espace32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            entry('Accueil', '/'),
            entry('Les balades', '/balades'),
            entry('Mes réservations', '/mes-reservations'),
            const SizedBox(height: Valeurs.espace24),
            OutlinedButton(onPressed: () => go('/bon-cadeau'), child: const Text('Offrir un bon cadeau')),
            const SizedBox(height: Valeurs.espace16),
            small(espaceGuideLabel(ref), () => go(espaceGuideRoute)),
            if (isSignedIn(ref))
              small('Se déconnecter', () {
                final authentication = ref.read(authenticationProvider.notifier);
                onClose();
                authentication.logout();
              })
            else
              small('Se connecter', () => go('/connexion')),
            small(contactEmail, writeToContact),
          ],
        ),
      ),
    );
  }
}
