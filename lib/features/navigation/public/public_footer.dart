import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/public_links.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The footer common to every public page, green over the whole width: the newsletter, the groups, the links, then the
/// year. Nobody stands on it. [PublicPage] puts it at the bottom of the page.
class PublicFooter extends ConsumerWidget {
  const PublicFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final body = text.bodyMedium?.copyWith(color: Valeurs.couleurSurface);

    Widget title(String label) => Padding(
      padding: const EdgeInsets.only(bottom: Valeurs.espace8),
      child: Semantics(
        header: true,
        headingLevel: 3,
        child: Text(label, style: text.titleMedium?.copyWith(color: Valeurs.couleurSurface)),
      ),
    );
    final groups = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title('Pour les groupes'),
        Text('École, entreprise, centre de loisirs : balades, ateliers et conférences sur devis.', style: body),
        const _FooterLink(label: contactEmail, onTap: writeToContact),
      ],
    );
    final links = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title('Balade EcoLogique'),
        _FooterLink(label: 'Les balades', onTap: () => context.go('/balades')),
        _FooterLink(label: 'Offrir un bon cadeau', onTap: () => context.go('/bon-cadeau')),
        _FooterLink(label: 'Solde d\'un bon cadeau', onTap: () => context.go('/bon-cadeau/solde')),
        _FooterLink(label: 'Mes réservations', onTap: () => context.go('/mes-reservations')),
      ],
    );
    const newsletter = NewsletterSignup(dark: true);

    return Container(
      width: double.infinity,
      color: Valeurs.couleurVert,
      padding: const EdgeInsets.only(top: Valeurs.espace48, bottom: Valeurs.espace24),
      child: PublicGrid(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(child: newsletter),
                  const SizedBox(width: Valeurs.espace48),
                  Expanded(child: groups),
                  const SizedBox(width: Valeurs.espace48),
                  Expanded(child: links),
                ],
              )
            else ...[
              newsletter,
              const SizedBox(height: Valeurs.espace32),
              groups,
              const SizedBox(height: Valeurs.espace32),
              links,
            ],
            const SizedBox(height: Valeurs.espace24),
            Wrap(
              spacing: Valeurs.espace24,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('© ${clock.now().year} Balade EcoLogique', style: body?.copyWith(fontSize: Valeurs.texte16)),
                _FooterLink(label: 'Instagram', onTap: () => openExternal(instagramUrl)),
                _FooterLink(label: espaceGuideLabel(ref), onTap: () => context.go(espaceGuideRoute)),
                if (isSignedIn(ref))
                  _FooterLink(label: 'Se déconnecter', onTap: () => ref.read(authenticationProvider.notifier).logout())
                else
                  _FooterLink(label: 'Se connecter', onTap: () => context.go('/connexion')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(color: Valeurs.couleurSurface, decoration: TextDecoration.underline, decorationColor: Valeurs.couleurSurface);
    // A 48 px target, the text centred in it; the focus ring in white on the green
    return Semantics(
      link: true,
      child: FocusRing(
        color: Valeurs.couleurSurface,
        gap: 0,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              heightFactor: 1,
              child: CleanBreaks(child: Text(label, style: style)),
            ),
          ),
        ),
      ),
    );
  }
}
