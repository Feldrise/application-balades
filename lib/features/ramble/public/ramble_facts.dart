import 'package:balade/core/constants.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:clock/clock.dart';
import 'package:intl/intl.dart';

/// What the public pages say about a balade: its dates, places and prices, in words.
extension RambleFacts on Ramble {
  DateTime? get localDate => date?.toLocal();

  /// Not cancelled, and still to come.
  bool get isUpcoming => !isCancelled && date != null && date!.isAfter(clock.now());

  bool get isFull => placesLeft != null && placesLeft! <= 0;

  /// 3 places left or less: the threshold of « Plus que N places ».
  bool get isFew => placesLeft != null && placesLeft! > 0 && placesLeft! <= 3;

  /// « Plus que 3 places », « Complet, liste d'attente », or the exact count of places left.
  String get placesText {
    if (placesLeft == null) return 'Places illimitées';
    if (isFull) return 'Complet, liste d\'attente';
    if (isFew) return placesLeft == 1 ? 'Plus qu\'une place' : 'Plus que $placesLeft places';
    return '$placesLeft places restantes';
  }

  /// The lowest tariff, or null without any.
  double? get fromPrice => prices.isEmpty ? null : prices.map((p) => p.amount).reduce((a, b) => a < b ? a : b);

  /// The highest tariff, the one of an adult since tariff labels are free; null without any.
  double? get adultPrice => prices.isEmpty ? null : prices.map((p) => p.amount).reduce((a, b) => a > b ? a : b);

  String? get coverUrl => coverImage == null || coverImage!.isEmpty ? null : '$kBaseUrl/uploads/ramble/$id/$coverImage';

  /// « 2h », « 1h30 », or null when unknown.
  String? get durationText {
    final d = estimatedDuration;
    if (d == null || d == Duration.zero) return null;
    final hours = d.inHours, minutes = d.inMinutes.remainder(60);
    if (hours == 0) return '$minutes min';
    return minutes == 0 ? '${hours}h' : '${hours}h${'$minutes'.padLeft(2, '0')}';
  }

  /// « 10h », « 14h30 ».
  String get hourText => localDate == null ? '' : hourOf(localDate!);
}

String hourOf(DateTime date) => DateFormat("H'h'mm", 'fr').format(date).replaceAll('h00', 'h');

/// « Samedi 19 décembre ».
String dayLong(DateTime date) => capitalized(DateFormat('EEEE d MMMM', 'fr').format(date));

/// « samedi 19 décembre », in a sentence.
String dayInSentence(DateTime date) => DateFormat('EEEE d MMMM', 'fr').format(date);

/// « 19 déc ».
String dayShort(DateTime date) => DateFormat('d MMM', 'fr').format(date).replaceAll('.', '');

/// « 12 € », « 12,50 € », with a no-break space that keeps « € » with its amount.
String euros(double amount) =>
    amount == amount.roundToDouble() ? '${amount.toStringAsFixed(0)}\u00a0€' : '${amount.toStringAsFixed(2).replaceAll('.', ',')}\u00a0€';

String capitalized(String text) => text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// The dates of the balade [ramble] among [rambles]: the balades with exactly the same title, sorted by date. A title
/// differing by a single character is another balade: the API does not link the dates of one balade.
List<Ramble> datesOf(Ramble ramble, Iterable<Ramble> rambles) {
  final dates = [
    for (final other in rambles)
      if (other.title == ramble.title && other.date != null) other,
  ];
  if (!dates.any((other) => other.id == ramble.id)) dates.add(ramble);
  return dates..sort((a, b) => (a.date ?? DateTime(0)).compareTo(b.date ?? DateTime(0)));
}

/// « Parking de l'étang, devant le panneau, Étang des Gayeulles, Rennes »: where to meet, then the [place] or the town,
/// unless the meeting [point] already names it.
String meetingAndPlace(String? point, String? place) {
  final where = point?.trim() ?? '', town = place?.trim() ?? '';
  if (where.isEmpty || town.isEmpty) return where + town;
  return where.toLowerCase().contains(town.toLowerCase()) ? where : '$where, $town';
}
