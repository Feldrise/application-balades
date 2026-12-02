import 'dart:math';

import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/reservations/models/reservation/create_reservation_request.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservation_draft.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'add_participants_provider.freezed.dart';

/// The participants a booker adds to their [reservation] of [ramble], all of them or none.
@freezed
abstract class ParticipantsAddition with _$ParticipantsAddition {
  const ParticipantsAddition._();

  const factory ParticipantsAddition({
    required Ramble ramble,
    required Reservation reservation,
    required ReservationDraft draft,
    @Default(false) bool isSubmitting,
    String? error,
  }) = _ParticipantsAddition;

  /// How many participants the reservation can still take under the per-reservation limit.
  int get room => ramble.maxParticipantsPerReservation - reservation.participants.length;

  /// Places left for an addition to a pending or confirmed reservation; a waiting reservation waits as a whole.
  int? get placesLeft => reservation.status == 'waiting_list' ? null : ramble.placesLeft;

  /// The participants typed do not fit in the places left.
  bool get doesNotFit => placesLeft != null && draft.total > placesLeft!;

  /// Nobody can be added: the reservation is at its limit, or the balade is full.
  bool get full => room <= 0 || (placesLeft != null && placesLeft! <= 0);
}

/// The addition of participants to a reservation of a balade, on the booking page of the balade.
final addParticipantsProvider = StateNotifierProvider.autoDispose
    .family<AddParticipantsNotifier, ParticipantsAddition, ({Ramble ramble, Reservation reservation})>(
      (ref, of) => AddParticipantsNotifier(ref, of.ramble, of.reservation),
    );

class AddParticipantsNotifier extends StateNotifier<ParticipantsAddition> {
  AddParticipantsNotifier(this._ref, Ramble ramble, Reservation reservation)
    : super(
        ParticipantsAddition(
          ramble: ramble,
          reservation: reservation,
          draft: ReservationDraft(
            prices: ramble.prices,
            maxParticipants: max(ramble.maxParticipantsPerReservation - reservation.participants.length, 1),
            bookerComes: false,
          ),
        ),
      );

  final Ref _ref;

  void increment(String priceLabel) => state = state.copyWith(draft: state.draft.increment(priceLabel));

  void decrement(String priceLabel) => state = state.copyWith(draft: state.draft.decrement(priceLabel));

  /// Changes the name of a line, or whether it is the person who books; its tariff comes from the counters.
  void updateParticipant(int index, {String? firstName, String? lastName, bool? isBooker}) =>
      state = state.copyWith(draft: state.draft.withParticipant(index, firstName: firstName, lastName: lastName, isBooker: isBooker));

  /// Adds the participants typed, then refreshes the reservations and the places left. Returns the reservation with
  /// the payment of the participants added to a confirmed reservation, or null when the addition failed: its error
  /// is then told.
  Future<ReservationWithPayment?> submit() async {
    final token = _ref.read(authenticationProvider)?.token;
    if (token == null || state.isSubmitting) return null;
    state = state.copyWith(isSubmitting: true, error: null);
    final rambleId = state.ramble.id;
    try {
      final participants = [
        for (final p in state.draft.participants)
          ParticipantRequest(firstName: p.firstName.trim(), lastName: p.lastName.trim(), priceLabel: p.priceLabel, isBooker: p.isBooker),
      ];
      final added = await _ref.read(reservationsServiceProvider).addParticipants(state.reservation.id, participants, token: token);
      _ref.invalidate(userReservationsProvider);
      _ref.invalidate(reservationProvider);
      _ref.invalidate(reservationRambleProvider(rambleId));
      if (mounted) state = state.copyWith(isSubmitting: false);
      return added;
    } on ReservationException catch (e) {
      if (e.reason == 'not_enough_places') _ref.invalidate(reservationRambleProvider(rambleId));
      if (mounted) state = state.copyWith(isSubmitting: false, error: reservationErrorMessage(e));
    } catch (_) {
      if (mounted) state = state.copyWith(isSubmitting: false, error: 'Impossible de joindre le serveur. Réessayez dans un instant.');
    }
    return null;
  }
}
