import 'package:balade/features/home/widgets/home_gift_band.dart';
import 'package:balade/features/home/widgets/home_guides.dart';
import 'package:balade/features/home/widgets/home_hero.dart';
import 'package:balade/features/home/widgets/home_reviews.dart';
import 'package:balade/features/home/widgets/next_rambles.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The home page `/`: the banner and « Bon à savoir », the next balades, the gift voucher band, the Google reviews and
/// the guides with their next balade, then the footer. Only the balades come from the API.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final upcoming = ref.watch(upcomingRamblesProvider(null));

    return PublicPage(
      children: [
        const HomeHero(),
        SizedBox(height: wide ? 96 : 56),
        NextRambles(upcoming: upcoming, onRetry: () => ref.invalidate(upcomingRamblesProvider(null))),
        SizedBox(height: wide ? 120 : 72),
        const HomeGiftBand(),
        SizedBox(height: wide ? 110 : 64),
        const HomeReviews(),
        SizedBox(height: wide ? 110 : 64),
        HomeGuides(upcoming: upcoming.value ?? const []),
      ],
    );
  }
}
