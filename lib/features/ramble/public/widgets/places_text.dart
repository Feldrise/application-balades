import 'package:balade/features/navigation/public/status_text.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:flutter/material.dart';

/// The places left of a balade, in words: « Plus que 3 places » in ochre from three down, « Complet, liste
/// d'attente » in dark red, else the exact count as a mention.
class PlacesText extends StatelessWidget {
  const PlacesText({super.key, required this.ramble, this.textAlign});

  final Ramble ramble;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    if (ramble.isFull) return StatusText(ramble.placesText, tone: StatusTone.over, textAlign: textAlign);
    if (ramble.isFew) return StatusText(ramble.placesText, tone: StatusTone.soon, textAlign: textAlign);
    if (ramble.placesLeft == null) return const SizedBox.shrink();
    return Text('${ramble.placesLeft} places', textAlign: textAlign, style: Theme.of(context).textTheme.labelSmall);
  }
}
