import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The places left of a balade: « Plus que N places » in cream at 3 places or less (the yellow of the call to action
/// would read as a button), « Complet · liste d'attente » in dark red. In the catalogue ([exact] false) there is no
/// badge otherwise, so that the badge keeps its urgency; on the balade page the exact count always shows.
class PlacesBadge extends StatelessWidget {
  const PlacesBadge({super.key, required this.ramble, this.exact = false});

  final Ramble ramble;
  final bool exact;

  /// Whether a badge shows for [ramble] in the catalogue.
  static bool showsInCatalogue(Ramble ramble) => ramble.isFull || ramble.isFew;

  @override
  Widget build(BuildContext context) {
    if (!exact && !showsInCatalogue(ramble)) return const SizedBox.shrink();
    final (background, foreground) = ramble.isFull
        ? (Charte.palePink, Charte.darkRed)
        : ramble.isFew
        ? (Charte.cream, Charte.ink)
        : (Charte.paleGreen, Charte.shadowGreen);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
      child: Text(
        ramble.placesText,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800, color: foreground),
      ),
    );
  }
}
