import 'package:balade/features/home/widgets/home_gift_band.dart';
import 'package:balade/features/home/widgets/home_guides.dart';
import 'package:balade/features/home/widgets/home_hero.dart';
import 'package:balade/features/home/widgets/home_reviews.dart';
import 'package:balade/features/home/widgets/next_rambles.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The home page `/`: the banner and « Bon à savoir », the next balades, the Google reviews beside a photo, the guides
/// with their next balade, then the gift voucher band before the footer. Only the balades come from the API. The gaps
/// between the sections vary, so that the page does not tick at one rhythm.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = PublicLayout.isWide(context);
    final upcoming = ref.watch(upcomingRamblesProvider(null));

    return PublicPage(
      children: [
        const HomeHero(),
        SizedBox(height: wide ? 88 : 56),
        NextRambles(upcoming: upcoming, onRetry: () => ref.invalidate(upcomingRamblesProvider(null))),
        SizedBox(height: wide ? 128 : 72),
        const HomeReviews(),
        SizedBox(height: wide ? 136 : 72),
        HomeGuides(upcoming: upcoming.value ?? const []),
        SizedBox(height: wide ? 112 : 64),
        const HomeGiftBand(),
      ],
    );
  }
}
