import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/public_links.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/themes/charte.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The footer common to every public page: shadow green, white text, yellow overlines, the man with binoculars
/// standing on it. [PublicPage] puts it at the bottom of the page.
class PublicFooter extends ConsumerWidget {
  const PublicFooter({super.key});

  /// How far the man with binoculars stands above the footer: the content above should leave him this room.
  static double illustrationOverhang(BuildContext context) => PublicLayout.isWide(context) ? 150 : 112;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final soft = Charte.surface.withValues(alpha: 0.8);
    final body = text.bodyMedium?.copyWith(color: soft);
    final small = text.labelMedium?.copyWith(fontWeight: FontWeight.w400, color: soft);

    final brand = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: Charte.surface, borderRadius: BorderRadius.circular(14)),
          child: const AppLogo(height: 34),
        ),
        const SizedBox(height: 16),
        Text('Des guides nature indépendants, passionnés par le vivant sous toutes ses formes.', style: body),
      ],
    );
    final groups = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GroupLabel('Pour les groupes', color: Charte.yellow),
        const SizedBox(height: 10),
        Text('École, entreprise, centre de loisirs : balades, ateliers et conférences sur devis.', style: body),
        const SizedBox(height: 6),
        _FooterLink(label: contactEmail, onTap: writeToContact, underline: true),
      ],
    );
    final links = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const GroupLabel('Balade EcoLogique', color: Charte.yellow),
        const SizedBox(height: 6),
        _FooterLink(label: 'Les balades', onTap: () => context.go('/balades')),
        _FooterLink(label: 'Offrir un bon cadeau', onTap: () => context.go('/bon-cadeau')),
        _FooterLink(label: 'Solde d\'un bon cadeau', onTap: () => context.go('/bon-cadeau/solde')),
        _FooterLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
      ],
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          color: Charte.shadowGreen,
          padding: EdgeInsets.fromLTRB(0, wide ? 64 : 48, 0, 28),
          child: PublicGrid(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: brand),
                      const SizedBox(width: 64),
                      Expanded(flex: 4, child: groups),
                      const SizedBox(width: 64),
                      Expanded(flex: 3, child: links),
                    ],
                  )
                else ...[
                  brand,
                  const SizedBox(height: 32),
                  groups,
                  const SizedBox(height: 32),
                  links,
                ],
                const SizedBox(height: 40),
                Align(
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: const NewsletterSignup(dark: true),
                  ),
                ),
                const SizedBox(height: 40),
                Divider(color: Charte.surface.withValues(alpha: 0.2)),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 20,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('© ${clock.now().year} Balade EcoLogique', style: small),
                    _FooterLink(label: 'Instagram', onTap: () => openExternal(instagramUrl), small: true),
                    _FooterLink(label: espaceGuideLabel(ref), onTap: () => context.go(espaceGuideRoute), small: true),
                    if (isSignedIn(ref))
                      _FooterLink(label: 'Se déconnecter', onTap: () => ref.read(authenticationProvider.notifier).logout(), small: true)
                    else
                      _FooterLink(label: 'Se connecter', onTap: () => context.go('/connexion'), small: true),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: wide ? 80 : 12,
          top: -illustrationOverhang(context) + 2,
          child: ExcludeSemantics(child: Image.asset('assets/illustrations/homme-jumelles.webp', height: illustrationOverhang(context) + 20)),
        ),
      ],
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap, this.underline = false, this.small = false});

  final String label;
  final VoidCallback onTap;
  final bool underline;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = small ? Charte.surface.withValues(alpha: 0.8) : Charte.surface;
    final style = (small ? text.labelMedium?.copyWith(fontWeight: FontWeight.w400) : text.labelLarge?.copyWith(fontSize: 15))?.copyWith(
      color: color,
      decoration: underline ? TextDecoration.underline : null,
      decorationColor: color,
    );
    // A 48 px target, the text centred in it; the focus ring in yellow on the shadow green
    return FocusRing(
      color: Charte.yellow,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(label, style: style)],
          ),
        ),
      ),
    );
  }
}
