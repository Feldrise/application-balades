import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'gift_voucher_coverage.freezed.dart';

/// Limits of the amount of a voucher, in whole euros, checked again by the API.
const giftVoucherMinimumAmount = 10;
const giftVoucherMaximumAmount = 300;

/// An amount suggested to the buyer, told by whom it lets go: « 40 € · un duo ».
@freezed
abstract class SuggestedAmount with _$SuggestedAmount {
  const factory SuggestedAmount(
    /// In whole euros.
    int amount,
    String who,
    String detail, {
    required int adults,
    @Default(0) int children,
  }) = _SuggestedAmount;
}

/// The amounts suggested, written in the app; 40 € is chosen beforehand.
const suggestedAmounts = [
  SuggestedAmount(20, 'une personne', '1 adulte', adults: 1),
  SuggestedAmount(40, 'un duo', '2 adultes', adults: 2),
  SuggestedAmount(70, 'une famille', '2 adultes et 2 enfants', adults: 2, children: 2),
];
const defaultSuggestedAmount = 40;

/// The balades a voucher pays, among [upcoming]: online payment and a tariff, a single time per title (the soonest).
List<Ramble> payableRambles(Iterable<Ramble> upcoming) {
  final titles = <String>{};
  return [
    for (final ramble in upcoming)
      if (ramble.paymentEnabled && ramble.prices.isNotEmpty && titles.add(ramble.title)) ramble,
  ];
}

/// The adult tariff of a balade: its highest, since tariff labels are free.
double _adult(Ramble ramble) => ramble.adultPrice!;

/// The child tariff of a balade: its lowest.
double _child(Ramble ramble) => ramble.fromPrice!;

/// What a voucher of [amount] euros lets offer on the [payable] balades (see [payableRambles]), never promising it is
/// enough: on how many balades a suggested amount pays its people, or about how many adult places a free amount pays.
/// [balade] is the title of the balade the buyer comes from, when its adult tariff is [amount].
String coverageText(List<Ramble>? payable, int amount, {String? balade}) {
  if (payable == null || payable.isEmpty) return 'Les tarifs changent d\'une balade à l\'autre.';
  final adults = payable.map(_adult).toList()..sort();
  final range = adults.first == adults.last
      ? 'Le tarif est de ${euros(adults.first)} par adulte'
      : 'Les tarifs vont de ${euros(adults.first)} à ${euros(adults.last)} par adulte selon la balade';
  const rule = 'si elle coûte plus, le reste se paie par carte ; si elle coûte moins, le solde reste sur le bon.';
  final start = 'Avec $amount\u00a0€, de quoi offrir';

  if (balade != null) return '$start une place adulte sur $balade. $range : $rule';

  final suggested = suggestedAmounts.where((s) => s.amount == amount).firstOrNull;
  if (suggested != null) {
    final covered = payable.where((r) => _adult(r) * suggested.adults + _child(r) * suggested.children <= amount).length;
    final share = covered == payable.length ? 'sur toutes les balades au programme' : 'sur $covered des ${payable.length} balades au programme';
    return '$start ${suggested.who} (${suggested.detail}) $share. $range : $rule';
  }

  final usual = _mostCommon(adults);
  final places = (amount / usual).floor();
  final what = switch (places) {
    0 => 'une partie d\'une place adulte',
    1 => 'une place adulte',
    _ => '$places places adultes',
  };
  return '$start environ $what au tarif le plus courant (${euros(usual)}). $range.';
}

/// The most common of [sorted] tariffs (sorted ascending), the lowest of the equally common.
double _mostCommon(List<double> sorted) {
  final counts = <double, int>{};
  for (final tariff in sorted) {
    counts[tariff] = (counts[tariff] ?? 0) + 1;
  }
  // Ascending order: the first of the most counted is the lowest
  return counts.entries.reduce((best, entry) => entry.value > best.value ? entry : best).key;
}

/// The amount of a voucher for an adult place on the balade whose adult tariff is [tariff] euros: rounded up to whole
/// euros, at least the minimum of a voucher, since the API takes vouchers of whole euros from that minimum.
int amountForTariff(double tariff) {
  final euros = tariff.ceil();
  return euros < giftVoucherMinimumAmount ? giftVoucherMinimumAmount : euros;
}

/// The gift voucher page offering the balade [rambleId]: its adult tariff as the free amount, and the balade itself
/// to name it under the amounts.
String offerBaladeLocation({required int rambleId, required double adultTariff}) {
  // In euros, as `?montant=` takes it: « 12 », « 12.5 »
  final amount = adultTariff == adultTariff.roundToDouble() ? adultTariff.toStringAsFixed(0) : '$adultTariff';
  return Uri(path: '/bon-cadeau', queryParameters: {'montant': amount, 'balade': '$rambleId'}).toString();
}
