import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:flutter/material.dart' show DateUtils;

/// Where a reservation stands for the person who booked it, at [now]: its status mixed with what is left to do, the
/// next step in one sentence, and the dated steps from the reservation to the balade. [ramble] tells whether the
/// balade is paid online; unknown (not loaded), it is not.
class BookingProgress {
  const BookingProgress(this.reservation, {required this.ramble, required this.now});

  final Reservation reservation;
  final Ramble? ramble;
  final DateTime now;

  bool get pays => ramble?.paymentEnabled ?? false;

  /// The status of the reservation; an unknown one is taken as cancelled.
  ReservationStatus get _status => ReservationStatus.tryParse(reservation.status) ?? ReservationStatus.cancelled;

  DateTime? get rambleDate => (reservation.ramble?.date ?? ramble?.date)?.toLocal();

  bool get isCancelled => _status == ReservationStatus.cancelled;

  bool get isPast => rambleDate != null && rambleDate!.isBefore(now);

  /// Within the confirmation period of a pending reservation.
  bool get canConfirmNow => canConfirm(reservation, now: now);

  /// Confirmed, paid online, with something left to pay: even after the balade.
  bool get toPay => pays && canPayBalance(reservation);

  /// Something to do now: confirm, or pay.
  bool get actionNeeded => canConfirmNow || toPay;

  /// What the call to action costs: the amount due.
  int get amountDue => reservation.amountDue;

  bool get isPaid => isReservationPaid(reservation);

  /// « À confirmer maintenant », « Confirmée · à payer »…
  BookingStatus get status {
    return switch (_status) {
      ReservationStatus.pending => canConfirmNow ? BookingStatus.toConfirmNow : BookingStatus.toConfirm,
      ReservationStatus.confirmed when toPay => BookingStatus.toPay,
      ReservationStatus.confirmed => isPaid ? BookingStatus.paid : BookingStatus.confirmed,
      ReservationStatus.waitingList => BookingStatus.waitingList,
      ReservationStatus.cancelled => BookingStatus.cancelled,
    };
  }

  /// What comes next, in one sentence.
  String get nextStep {
    final deadline = confirmationDeadline(reservation)?.toLocal();
    final opening = confirmationOpening(reservation)?.toLocal();
    switch (_status) {
      case ReservationStatus.pending:
        if (deadline == null || opening == null) return 'Vous confirmerez qui vient 3 jours avant la balade, une fois sa date fixée.';
        // Only the confirmation has a deadline: the payment can wait, even after the balade (ADR 0002 and 0003). The
        // dated steps below tell it, once.
        if (canConfirmNow) {
          return 'Confirmez qui vient avant le ${dayAndMonth(deadline)} à ${hourOf(deadline)}, sinon la réservation est annulée.';
        }
        if (now.isBefore(opening)) return 'Vous confirmerez qui vient ${confirmationWindow(opening, deadline)}.';
        return 'Le délai de confirmation est dépassé : la réservation n\'a pas été confirmée à temps.';
      case ReservationStatus.confirmed:
        if (pays && reservation.hasMissingPrices) return 'Précisez le tarif de chaque participant pour payer ce qui reste.';
        if (toPay) return 'Il reste ${formatMoney(amountDue)} à payer. ${paymentTiming(pays: true, confirmed: true)}';
        if (isPast) return 'Merci d\'être venus !';
        final date = rambleDate;
        return date == null ? 'Tout est en ordre.' : 'Tout est en ordre. Rendez-vous le ${dayAndMonth(date)} à ${hourOf(date)}.';
      case ReservationStatus.waitingList:
        return 'Vous passerez en entier dès que la place le permettra. On vous écrit à ce moment-là.';
      case ReservationStatus.cancelled:
        return 'Cette réservation est annulée.';
    }
  }

  /// The dated steps still say something: to confirm, or confirmed and the balade to come.
  bool get showsSteps => switch (_status) {
    ReservationStatus.pending => true,
    ReservationStatus.confirmed => !isPast,
    ReservationStatus.waitingList || ReservationStatus.cancelled => false,
  };

  /// The dated steps, from the reservation to the balade.
  List<TunnelStep> get steps {
    final confirmed = _status == ReservationStatus.confirmed;
    return bookingSteps(
      rambleDate: rambleDate,
      // Once confirmed, the payment is mentioned only while something is left to pay.
      pays: confirmed ? toPay : pays,
      meetingPoint: meetingPointOf(ramble),
      guides: ramble?.guides ?? const [],
      now: now,
      // The same window as the next step: the deadline of the API when it gives one.
      confirmationOpening: confirmationOpening(reservation)?.toLocal(),
      confirmationDeadline: confirmationDeadline(reservation)?.toLocal(),
      confirmed: confirmed,
      met: confirmed && isPast,
    );
  }

  /// The step to do now: confirming, or going to the balade (the payment, without deadline, is not a step).
  int? get currentStep => switch (_status) {
    ReservationStatus.pending => 1,
    ReservationStatus.confirmed => isPast ? null : 2,
    ReservationStatus.waitingList || ReservationStatus.cancelled => null,
  };
}

/// The statuses of a reservation as its booker sees them, each with what is left to do.
enum BookingStatus {
  toConfirmNow('À confirmer maintenant'),
  toConfirm('Réservée · à confirmer'),
  toPay('Confirmée · à payer'),
  confirmed('Confirmée'),
  paid('Confirmée · payée'),
  waitingList('Liste d\'attente'),
  cancelled('Annulée');

  const BookingStatus(this.label);

  final String label;
}

/// Where to meet: the meeting point, else the place of the balade.
String? meetingPointOf(Ramble? ramble) {
  if (ramble == null) return null;
  final point = ramble.meetingPoint?.trim() ?? '';
  if (point.isNotEmpty) return point;
  final place = ramble.location?.trim() ?? '';
  return place.isEmpty ? null : place;
}

/// When the confirmation is possible, e.g. « entre le 28 novembre et le 30 novembre à 22h », or « le 30 novembre,
/// avant 22h » when it opens and closes the same day.
String confirmationWindow(DateTime opening, DateTime deadline) => DateUtils.isSameDay(opening, deadline)
    ? 'le ${dayAndMonth(deadline)}, avant ${hourOf(deadline)}'
    : 'entre le ${dayAndMonth(opening)} et le ${dayAndMonth(deadline)} à ${hourOf(deadline)}';

/// The three dated steps of a reservation: booked without paying ([bookedToday]: being booked now), confirmed from
/// [confirmationOpening] until [confirmationDeadline] (by default 3 days and 12 hours before the balade; the confirmation
/// opens the payment, without deadline), then the meeting with the guides. Booked within 3 days of the balade, the
/// confirmation is immediate.
List<TunnelStep> bookingSteps({
  required DateTime? rambleDate,
  required bool pays,
  required String? meetingPoint,
  required List<Guide> guides,
  required DateTime now,
  DateTime? confirmationOpening,
  DateTime? confirmationDeadline,
  bool bookedToday = false,
  bool confirmed = false,
  bool met = false,
}) {
  final opening = confirmationOpening ?? rambleDate?.subtract(kConfirmationPeriod);
  final deadline = confirmationDeadline ?? rambleDate?.subtract(kConfirmationDeadlineBeforeRamble);
  final immediate = bookedToday && opening != null && !now.isBefore(opening);
  final names = guides.map((g) => g.firstName).toList();
  final withGuides = names.isEmpty
      ? 'avec votre guide'
      : 'avec ${names.length == 1 ? names.single : '${names.sublist(0, names.length - 1).join(', ')} et ${names.last}'}';
  return [
    (
      when: bookedToday ? 'AUJOURD\'HUI' : 'RÉSERVÉE',
      what: bookedToday ? 'Vous réservez, sans rien payer.' : 'Vous avez réservé, sans rien payer.',
      done: true,
    ),
    if (confirmed && !bookedToday)
      (when: 'CONFIRMÉE', what: 'Votre réservation est confirmée.${pays ? ' ${paymentTiming(pays: true, confirmed: true)}' : ''}', done: true)
    else if (immediate)
      (
        when: 'AUJOURD\'HUI',
        what:
            'La balade a lieu dans moins de 3 jours : votre réservation est confirmée tout de suite.${pays ? ' ${paymentTiming(pays: true, confirmed: true)}' : ''}',
        done: confirmed,
      )
    else
      (
        when: opening == null || deadline == null
            ? '3 JOURS AVANT LA BALADE'
            : DateUtils.isSameDay(opening, deadline)
            ? 'LE ${dayAndMonth(deadline).toUpperCase()}, AVANT ${hourOf(deadline).toUpperCase()}'
            : 'DU ${dayAndMonth(opening).toUpperCase()} AU ${dayAndMonth(deadline).toUpperCase()} À ${hourOf(deadline).toUpperCase()}',
        what: pays
            ? 'Vous confirmez qui vient. ${paymentTiming(pays: true)} On vous prévient par email.'
            : 'Vous confirmez qui vient. On vous prévient par email.',
        done: confirmed,
      ),
    (
      when: rambleDate == null ? 'LE JOUR DE LA BALADE' : dateAndHour(rambleDate).toUpperCase(),
      what: meetingPoint == null ? 'Rendez-vous $withGuides.' : 'Rendez-vous : $meetingPoint, $withGuides.',
      done: met,
    ),
  ];
}
