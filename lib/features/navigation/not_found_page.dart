import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shown for an address that does not exist, e.g. an old link.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) => PublicPage(
    title: 'Page introuvable',
    children: [
      SizedBox(height: PublicLayout.top(context)),
      PublicGrid(
        child: Align(
          alignment: Alignment.centerLeft,
          child: EmptyState(
            living: Living.deer,
            pose: Pose.dos,
            title: 'Cette page est introuvable',
            message: 'L\'adresse est peut-être incomplète, ou la balade a été retirée du programme.',
            action: Wrap(
              spacing: Valeurs.espace24,
              runSpacing: Valeurs.espace12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
                UnderlinedLink(label: 'Retour à l\'accueil', onTap: () => context.go('/')),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
