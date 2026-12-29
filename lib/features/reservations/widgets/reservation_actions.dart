import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/navigation/public/message.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Participants can be modified until the reservation is paid.
bool canModifyParticipants(Reservation reservation) => reservation.status != 'cancelled' && !reservation.hasSuccessfulPayment;

/// Once paid, the unknown tariff of a participant can still be specified, so that the balance can be paid.
bool canSpecifyMissingPrice(Reservation reservation, Participant participant) =>
    reservation.status != 'cancelled' && reservation.hasSuccessfulPayment && participant.priceMissing;

/// Participants can be added to a reservation that is not cancelled; added to a confirmed reservation,
/// they are confirmed with it and their tariffs are paid right away.
bool canAddParticipants(Reservation reservation) => reservation.status != 'cancelled';

/// How long before the ramble the booker is asked to confirm and pay.
const kConfirmationPeriod = Duration(days: 3);

/// How long before the ramble the confirmation deadline falls: unconfirmed reservations are then cancelled.
const kConfirmationDeadlineBeforeRamble = Duration(hours: 12);

/// When the confirmation opens: 3 days before the ramble, null when the ramble has no date.
DateTime? confirmationOpening(Reservation reservation) => reservation.ramble?.date?.subtract(kConfirmationPeriod);

/// The confirmation deadline: 12 hours before the ramble, null when the ramble has no date.
DateTime? confirmationDeadline(Reservation reservation) =>
    reservation.confirmationDeadline ?? reservation.ramble?.date?.subtract(kConfirmationDeadlineBeforeRamble);

/// A pending reservation can be confirmed from 3 days before the ramble until its confirmation deadline, as the API allows.
bool canConfirm(Reservation reservation, {required DateTime now}) {
  if (reservation.status != 'pending') return false;
  final opening = confirmationOpening(reservation);
  final deadline = confirmationDeadline(reservation);
  return opening != null && deadline != null && !now.isBefore(opening) && now.isBefore(deadline);
}

/// Why a pending reservation cannot be confirmed at [now], null when it can or when it is not pending.
String? confirmationUnavailableReason(Reservation reservation, {required DateTime now}) {
  if (reservation.status != 'pending' || canConfirm(reservation, now: now)) return null;
  final opening = confirmationOpening(reservation);
  if (opening == null) return 'La confirmation ouvrira 3 jours avant la balade, une fois sa date fixée.';
  if (now.isBefore(opening)) {
    return 'La confirmation ouvrira le ${DateFormat('dd/MM/yyyy à HH:mm', 'fr').format(opening.toLocal())}, 3 jours avant la balade.';
  }
  return 'Le délai de confirmation est dépassé : la réservation n\'a pas été confirmée à temps.';
}

/// The balance of a confirmed reservation can be paid, even after the ramble.
bool canPayBalance(Reservation reservation) => reservation.status == 'confirmed' && !reservation.hasMissingPrices && amountDue(reservation) > 0;

/// The amount in cents left to pay, computed by the API: the estimated amount minus the amount paid and kept,
/// a partially refunded payment counting for its net amount.
int amountDue(Reservation reservation) => reservation.amountDue;

/// Where the booker pays what their reservation still owes.
String reservationPaymentLocation(int reservationId) => '/mes-reservations/$reservationId/paiement';

/// The message shown to the booker when the API refuses a change on their reservation.
String reservationErrorMessage(ReservationException error) {
  switch (error.reason) {
    case 'not_enough_places':
      return 'Il ne reste pas assez de places sur cette balade pour ajouter tous ces participants : aucun n\'a été ajouté.';
    case 'too_many_participants':
      return 'Votre réservation compterait trop de participants pour cette balade.';
    case 'invalid_price':
      return 'Chaque participant doit avoir un tarif de cette balade.';
    case 'reservation_paid':
      return 'La réservation est déjà payée : ses participants ne peuvent plus être modifiés.';
    case 'reservation_cancelled':
      return 'Cette réservation est annulée.';
    case 'missing_prices':
      return 'Précisez d\'abord le tarif de chaque participant : le montant à payer doit être complet.';
    case 'reservation_waiting_list':
      return 'Votre réservation est en liste d\'attente : elle ne peut pas encore être confirmée.';
    case 'confirmation_not_open':
      return 'La confirmation n\'est pas encore ouverte : elle ouvre 3 jours avant la balade.';
    case 'confirmation_deadline_passed':
      return 'Le délai de confirmation, 12 heures avant la balade, est dépassé.';
    case 'ramble_cancelled':
      return 'La balade est annulée : la réservation ne peut plus être confirmée, payée ni complétée.';
    case 'ramble_started':
      return 'La balade a commencé : il n\'est plus possible d\'ajouter des participants.';
    case 'second_booker':
      return 'Un seul participant peut être la personne qui réserve.';
    case 'gift_voucher_unknown':
      return 'Aucun bon cadeau ne correspond à ce code. Vérifiez-le et réessayez.';
    case 'gift_voucher_expired':
      return 'Ce bon cadeau est expiré : il ne peut plus être utilisé.';
    case 'gift_voucher_exhausted':
      return 'Ce bon cadeau est épuisé : il ne lui reste rien.';
    case 'gift_voucher_cancelled':
      return 'Ce bon cadeau a été annulé : il ne peut plus être utilisé.';
    case 'online_payment_disabled':
      return 'Cette balade ne se paie pas en ligne : les bons cadeaux ne s\'y appliquent pas.';
    case 'reservation_not_confirmed':
      return 'Confirmez d\'abord votre réservation : le bon cadeau s\'utilise au paiement.';
    case 'nothing_to_pay':
      return 'Il ne reste rien à payer sur cette réservation.';
    case 'payment_being_collected':
      return 'Un paiement par carte de cette réservation est en cours de validation. Réessayez dans quelques minutes.';
    case 'too_many_attempts':
      return 'Trop de codes inconnus ont été essayés. Réessayez dans une heure.';
    default:
      return error.message;
  }
}

/// Runs [change] with the booker's token, refreshes "Mes réservations" and tells the refusal of the API.
/// Returns the reservation as saved, or null when the change failed.
Future<Reservation?> _runChange(BuildContext context, WidgetRef ref, Future<Reservation> Function(ReservationsService service, String token) change) async {
  Future<void> tellFailure(String message) async {
    if (context.mounted) await _tellFailure(context, message);
  }

  final token = ref.read(authenticationProvider)?.token;
  if (token == null) {
    await tellFailure('Veuillez vous reconnecter.');
    return null;
  }

  try {
    final reservation = await change(ref.read(reservationsServiceProvider), token);
    ref.invalidate(userReservationsProvider);
    ref.invalidate(reservationProvider);
    return reservation;
  } on ReservationException catch (e) {
    await tellFailure(reservationErrorMessage(e));
  } catch (_) {
    await tellFailure('Impossible de joindre le serveur. Réessayez dans un instant.');
  }
  return null;
}

/// Tells what was not done, until the booker has read it: never a message that leaves by itself.
Future<void> _tellFailure(BuildContext context, String message) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Rien n\'a été changé'),
    content: Text(message),
    actions: [OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fermer'))],
  ),
);

Future<bool> _confirm(BuildContext context, {required String title, required String message, required String action}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Retour')),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Removes [participant] after confirmation; removing the last one cancels the reservation.
Future<void> removeParticipant(BuildContext context, WidgetRef ref, Reservation reservation, Participant participant) async {
  final isLast = reservation.participants.length == 1;
  final confirmed = await _confirm(
    context,
    title: 'Retirer ${participant.firstName} ${participant.lastName} ?',
    message: isLast ? 'C\'est le dernier participant : toute la réservation sera annulée et ses places libérées.' : 'Sa place sera libérée.',
    action: 'Retirer',
  );
  if (!confirmed || !context.mounted) return;

  final saved = await _runChange(context, ref, (service, token) => service.removeParticipant(reservation.id, participant.id, token: token));
  if (saved != null && context.mounted) _afterRelease(context, isLast ? 'Réservation annulée' : 'Participant retiré');
}

/// Cancels the whole reservation after confirmation.
Future<void> cancelReservation(BuildContext context, WidgetRef ref, Reservation reservation) async {
  final confirmed = await _confirm(
    context,
    title: 'Annuler la réservation ?',
    message:
        'Toute la réservation (${reservation.participants.length} participant${reservation.participants.length > 1 ? 's' : ''}) sera annulée et ses places libérées.',
    action: 'Annuler la réservation',
  );
  if (!confirmed || !context.mounted) return;

  final saved = await _runChange(context, ref, (service, token) => service.cancelReservation(reservation.id, token: token));
  if (saved != null && context.mounted) _afterRelease(context, 'Réservation annulée');
}

/// After a removal or a cancellation, tells it is done; the booker of a paid reservation is invited to contact the
/// guide on the page (see [refundToAskTheGuide]).
void _afterRelease(BuildContext context, String done) => showBriefMessage(ScaffoldMessenger.of(context), done);

/// More was paid than the reservation now costs, after a removal or a cancellation: no refund is automatic, the
/// booker is invited to contact the guide (ADR 0002).
bool refundToAskTheGuide(Reservation reservation) {
  if (reservation.amountPaid <= 0) return false;
  if (reservation.status == 'cancelled') return true;
  return !reservation.hasMissingPrices && reservation.amountPaid > reservation.estimatedAmount;
}

/// Changes the name or tariff of a participant before payment, or specifies their missing tariff once paid. Returns
/// whether it was saved; a refusal is told.
Future<bool> saveParticipant(
  BuildContext context,
  WidgetRef ref,
  Reservation reservation,
  Participant participant, {
  required String firstName,
  required String lastName,
  required String priceLabel,
}) async {
  final saved = await _runChange(
    context,
    ref,
    (service, token) =>
        service.updateParticipant(reservation.id, participant.id, firstName: firstName, lastName: lastName, priceLabel: priceLabel, token: token),
  );
  if (saved != null && context.mounted) showBriefMessage(ScaffoldMessenger.of(context), 'Participant modifié');
  return saved != null;
}
