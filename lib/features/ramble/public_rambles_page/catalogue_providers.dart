import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The balades to come, soonest first, in a zone (a key of [rambleZoneLabels]) or in all of them when null. The API
/// filters the zone (`?zone=`) and the cancelled balades; the app leaves out the past ones.
final upcomingRamblesProvider = FutureProvider.autoDispose.family<List<Ramble>, String?>((ref, zone) async {
  final rambles = await RamblesService.instance.fetchRambles(zone: zone, isCancelled: false);
  return [
    for (final ramble in rambles)
      if (ramble.isUpcoming) ramble,
  ]..sort((a, b) => a.date!.compareTo(b.date!));
});
