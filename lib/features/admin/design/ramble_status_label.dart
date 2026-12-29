import 'package:balade/features/navigation/public/status_text.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:flutter/material.dart';

/// Where a balade stands for its visitors: Annulée, Brouillon, Programmée or Publiée.
(String, StatusTone) rambleStatus(Ramble ramble) {
  if (ramble.isCancelled) return ('Annulée', StatusTone.over);
  if (ramble.isDraft) return ('Brouillon', StatusTone.plain);
  if (ramble.isScheduled) return ('Programmée', StatusTone.plain);
  return ('Publiée', StatusTone.good);
}

/// The status of a balade, in a word.
class RambleStatusLabel extends StatelessWidget {
  const RambleStatusLabel({super.key, required this.ramble, this.dense = false});

  final Ramble ramble;

  /// At the size of a table.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (label, tone) = rambleStatus(ramble);
    return StatusText(label, tone: tone, dense: dense);
  }
}
