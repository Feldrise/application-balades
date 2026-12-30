import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The top of the home page: what one comes for, « Voir les balades » and « Offrir une balade », facing a deer bigger
/// than whoever points at it.
class HomeOpening extends StatelessWidget {
  const HomeOpening({super.key});

  @override
  Widget build(BuildContext context) => PublicOpening(
    onHill: true,
    scene: const Scene(living: Living.deer, pose: Pose.dos, height: 340),
    words: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeading(
          title: 'Sortez observer le vivant, tout près de chez vous',
          lead:
              'Des guides passionnés vous montrent la nature qui vous entoure : champignons, oiseaux, plantes sauvages… Partout, même juste à côté de chez vous.',
        ),
        const SizedBox(height: Valeurs.espace16),
        Wrap(
          spacing: Valeurs.espace24,
          runSpacing: Valeurs.espace12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
            UnderlinedLink(label: 'Offrir une balade', color: Valeurs.couleurEncre, onTap: () => context.go('/bon-cadeau')),
          ],
        ),
      ],
    ),
  );
}
