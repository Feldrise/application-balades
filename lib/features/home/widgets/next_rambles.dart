import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// How many days of balades the home page shows.
const _shown = 4;

/// The sessions of one balade held on one day: the same title, place and guides, the same date, soonest first.
typedef RambleDay = List<Ramble>;

/// [rambles] (soonest first) grouped by balade and by day: two sessions of the same balade on the same day make one
/// line, « 10h, 10 places » and « 14h, plus que 2 places ».
List<RambleDay> rambleDays(List<Ramble> rambles) {
  final days = <RambleDay>[];
  for (final ramble in rambles) {
    final date = ramble.localDate;
    final same = days.where((day) {
      final first = day.first;
      return first.title == ramble.title &&
          first.location == ramble.location &&
          _guideIds(first) == _guideIds(ramble) &&
          date != null &&
          first.localDate != null &&
          DateUtils.isSameDay(first.localDate, date);
    }).firstOrNull;
    if (same != null) {
      same.add(ramble);
    } else {
      days.add([ramble]);
    }
  }
  return days;
}

String _guideIds(Ramble ramble) => (ramble.guides.map((guide) => guide.id).toList()..sort()).join(',');

/// « Les prochaines balades », from the API: a row per day and balade, with the sessions of the day and their places.
/// « Tout le programme » leads to the catalogue.
class NextRambles extends StatelessWidget {
  const NextRambles({super.key, required this.upcoming, required this.onRetry});

  /// The balades to come, soonest first; loading or failed as told.
  final AsyncValue<List<Ramble>> upcoming;

  /// Loads the programme again, after it failed.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          title: 'Les prochaines balades',
          trailing: UnderlinedLink(label: 'Tout le programme', onTap: () => context.go('/balades')),
        ),
        const SizedBox(height: Valeurs.espace16),
        upcoming.when(
          // The room of four rows
          loading: () => const PublicLoading(height: 4 * 128),
          error: (_, _) => ProgrammeFailed(onRetry: onRetry),
          data: (rambles) {
            final days = rambleDays(rambles).take(_shown).toList();
            if (days.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Les prochaines dates arrivent bientôt.', style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: Valeurs.espace16),
                  const NewsletterSignup(),
                ],
              );
            }
            return ProgrammeList(rows: [for (final day in days) ProgrammeRow(sessions: day)]);
          },
        ),
      ],
    );
  }
}
