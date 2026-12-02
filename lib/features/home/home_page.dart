import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The home page `/`: for now its banner only; the next balades, the gift voucher band, the reviews and the guides
/// come with the home page ticket.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;
    final title = (wide ? text.displayLarge : text.displaySmall)!;

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Overline('Balades nature guidées'),
        const SizedBox(height: 12),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Sortez observer '),
              TextSpan(
                text: 'le vivant',
                style: title.copyWith(fontFamily: Charte.lora, fontStyle: FontStyle.italic, fontWeight: FontWeight.w400, color: Charte.shadowGreen),
              ),
              const TextSpan(text: ', tout près de chez vous'),
            ],
          ),
          style: title,
        ),
        const SizedBox(height: 14),
        Text(
          'Des balades avec des guides naturalistes passionnés, à Rennes et en Brocéliande.',
          style: text.bodyLarge?.copyWith(color: Charte.muted, fontSize: wide ? 18 : 16),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 20,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CallToActionButton(label: 'Voir les balades', onPressed: () => context.go('/balades')),
            TextButton(onPressed: () => context.go('/bon-cadeau'), child: const Text('Offrir une balade')),
          ],
        ),
      ],
    );

    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(wide ? 24 : 0),
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: Image.asset('assets/images/accueil-gayeulles.webp', fit: BoxFit.cover, semanticLabel: 'Un groupe en cercle, en balade aux Gayeulles'),
      ),
    );

    return PublicPage(
      children: [
        if (wide) ...[
          const SizedBox(height: 56),
          PublicGrid(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: words),
                const SizedBox(width: 56),
                Expanded(child: photo),
              ],
            ),
          ),
        ] else ...[
          photo,
          const SizedBox(height: 24),
          PublicGrid(child: words),
        ],
      ],
    );
  }
}
