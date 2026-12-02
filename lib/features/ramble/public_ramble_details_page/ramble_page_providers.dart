import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/ramble/public_rambles_page/catalogue_providers.dart';
import 'package:balade/features/ramble/rambles_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A balade and all its dates, sorted: the balades to come with exactly its title, itself included.
typedef RambleWithDates = ({Ramble ramble, List<Ramble> dates});

/// The balade [id] with its dates. Without the programme, the balade is its only date.
final rambleWithDatesProvider = FutureProvider.autoDispose.family<RambleWithDates, int>((ref, id) async {
  final ramble = await RamblesService.instance.fetchRamble(id);
  List<Ramble> upcoming;
  try {
    upcoming = await ref.watch(upcomingRamblesProvider(null).future);
  } catch (_) {
    upcoming = const [];
  }
  return (ramble: ramble, dates: datesOf(ramble, upcoming));
});
