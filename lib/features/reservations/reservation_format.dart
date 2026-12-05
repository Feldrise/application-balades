import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:clock/clock.dart';

/// Formats an amount in cents, "Gratuit" when it is zero. A no-break space keeps « € » with its amount.
String formatCents(int cents) {
  if (cents == 0) return 'Gratuit';
  final euros = cents ~/ 100;
  final rest = cents % 100;
  return rest == 0 ? '$euros\u00a0€' : '$euros,${rest.toString().padLeft(2, '0')}\u00a0€';
}

/// Formats an amount of money in cents, « 0 € » when it is zero, « -10 € » when negative: a balance, an amount left
/// to pay or owed, never a price.
String formatMoney(int cents) => cents == 0 ? '0\u00a0€' : (cents < 0 ? '-${formatCents(-cents)}' : formatCents(cents));

/// « Bon cadeau » for a purchased gift voucher, « Bon offert » for an offered one.
String giftVoucherKindLabel(String kind) => kind == 'offered' ? 'Bon offert' : 'Bon cadeau';

/// A use of a gift voucher on a reservation, e.g. « Bon cadeau ****-****-****-PQRS · 2 € recrédité ».
String giftVoucherUseLabel(ReservationGiftVoucherUse use) {
  final recredited = use.recreditedAmount > 0 ? ' · ${formatMoney(use.recreditedAmount)} recrédité' : '';
  return '${giftVoucherKindLabel(use.kind)} ${use.code}$recredited';
}

/// Formats an amount in euros, as given by the API for a tariff.
String formatEuros(double euros) {
  final cents = (euros * 100).round();
  return cents == 0 ? '0\u00a0€' : formatCents(cents);
}

/// Formats the estimated amount of a reservation, without presenting unknown tariffs as free.
String formatReservationAmount(Reservation reservation) {
  if (!reservation.hasMissingPrices) return formatCents(reservation.estimatedAmount);
  if (reservation.estimatedAmount == 0) return 'Tarif à préciser';
  return '${formatCents(reservation.estimatedAmount)} + tarifs à préciser';
}

/// The name of the booker: their participant line, or else the contact email.
String bookerName(Reservation reservation) {
  for (final participant in reservation.participants) {
    if (participant.isBooker) return '${participant.firstName} ${participant.lastName}';
  }
  return reservation.contactEmail;
}

/// The reservation is paid in full: something was paid and nothing is left to pay.
bool isReservationPaid(Reservation reservation) => reservation.amountPaid > 0 && reservation.amountDue <= 0;

/// The payment of a reservation as the management area shows it: « Payé 24 € » once paid, else the amount.
String formatReservationPayment(Reservation reservation) =>
    isReservationPaid(reservation) ? 'Payé ${formatCents(reservation.amountPaid)}' : formatReservationAmount(reservation);

/// The tariff of a participant, e.g. « Adulte · 12 € », or « tarif à préciser » when it is unknown (migrated data).
String formatParticipantTariff(Participant participant) {
  if (participant.priceMissing) return 'tarif à préciser';
  if (participant.priceLabel.isEmpty) return '';
  return '${participant.priceLabel} · ${formatEuros(participant.priceAmount)}';
}

/// What the card paid on [reservation], in cents: as the API gives it, else what was paid less the gift vouchers used.
int paidByCard(Reservation reservation) {
  if (reservation.amountPaidByCard > 0) return reservation.amountPaidByCard;
  final vouchers = reservation.giftVoucherUses.fold(0, (sum, use) => sum + use.netAmount);
  return reservation.amountPaid - vouchers;
}

/// When the payment comes, as the glossary tells it: the confirmation, 3 days before the balade, opens the payment,
/// which stays possible even after the balade. A balade without online payment promises no payment. [confirmed]: the
/// payment is already open. Every page that tells when the booker pays says it with these sentences.
String paymentTiming({required bool pays, bool confirmed = false}) {
  if (!pays) return 'Rien à payer en ligne.';
  return confirmed
      ? 'Le paiement est ouvert, par carte ou bon cadeau, même après la balade.'
      : 'Le paiement s\'ouvre à la confirmation et reste possible même après la balade.';
}

/// What happens after booking, before the reservation is made: the confirmation 3 days before, then the payment. Within
/// those 3 days of a balade still to come on [rambleDate], the reservation is confirmed right away if its participants
/// fit in the places left, as the booking steps tell; otherwise it goes to the waiting list. A [full] balade promises
/// no confirmation.
String bookingTiming({required bool pays, DateTime? rambleDate, bool full = false}) {
  final now = clock.now();
  final immediate = !full && rambleDate != null && rambleDate.isAfter(now) && !now.isBefore(rambleDate.subtract(kConfirmationPeriod));
  if (immediate) {
    return 'La balade a lieu dans moins de 3\u00a0jours\u00a0: s\'il reste assez de places, la réservation est confirmée tout de suite. ${paymentTiming(pays: pays)}';
  }
  return 'Vous confirmez qui vient 3 jours avant la balade. ${paymentTiming(pays: pays)}';
}

/// Under the estimated total of a reservation being made.
String nothingToPayToday({required bool pays, DateTime? rambleDate, bool full = false}) =>
    'Rien à payer aujourd\'hui. ${bookingTiming(pays: pays, rambleDate: rambleDate, full: full)}';

/// Under the estimated total of participants added to a reservation that does not pay them right away: adding
/// participants does not confirm it.
String nothingToPayForAddition({required bool pays}) => 'Rien à payer aujourd\'hui. ${paymentTiming(pays: pays)}';
