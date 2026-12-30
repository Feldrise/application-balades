import 'package:balade/features/home/widgets/home_gift_block.dart';
import 'package:balade/features/home/widgets/home_guides.dart';
import 'package:balade/features/home/widgets/home_opening.dart';
import 'package:balade/features/home/widgets/home_reviews.dart';
import 'package:balade/features/home/widgets/next_rambles.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The home page `/`: the scene and « Voir les balades », the next balades right under them, « Bon à savoir », the
/// Google reviews, the guides with their next balade, then the gift voucher. Only the balades come from the API:
/// when they do not load, the message takes the place of their list and the rest of the page stays.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingRamblesProvider(null));
    const gap = SizedBox(height: Valeurs.espace48);
    return PublicPage(
      children: [
        const PageTop(child: HomeOpening()),
        PublicGrid(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NextRambles(upcoming: upcoming, onRetry: () => ref.invalidate(upcomingRamblesProvider(null))),
              gap,
              const _GoodToKnow(),
              gap,
              const HomeReviews(),
              gap,
              HomeGuides(upcoming: upcoming.valueOrNull),
              gap,
              const HomeGiftBlock(),
            ],
          ),
        ),
      ],
    );
  }
}

/// « Bon à savoir », the essentials in one sentence.
class _GoodToKnow extends StatelessWidget {
  const _GoodToKnow();

  @override
  Widget build(BuildContext context) => PublicBlock(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Bon à savoir'),
        const SizedBox(height: Valeurs.espace8),
        Text(
          'On part en petits groupes de 8 à 10 personnes, dès 6 ans, pour 1h30 à 2h, à Rennes et en Brocéliande, toujours avec un guide naturaliste diplômé.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ],
    ),
  );
}
