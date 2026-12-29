import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The gift voucher at the end of the home page: « Offrez une balade, ils choisiront la date » and « Offrir un bon
/// cadeau », in white since the yellow of the page is for the balades.
class HomeGiftBlock extends StatelessWidget {
  const HomeGiftBlock({super.key});

  @override
  Widget build(BuildContext context) => PublicBlock(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Offrez une balade, ils choisiront la date'),
        const SizedBox(height: Valeurs.espace8),
        Text(
          'Le montant de votre choix, valable 12 mois sur toutes les balades avec paiement en ligne. Vous le recevez en PDF, prêt à imprimer.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: Valeurs.espace16),
        OutlinedButton(onPressed: () => context.go('/bon-cadeau'), child: const Text('Offrir un bon cadeau')),
      ],
    ),
  );
}
