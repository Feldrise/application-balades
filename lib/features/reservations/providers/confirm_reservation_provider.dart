import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/reservations/widgets/reservation_actions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'confirm_reservation_provider.freezed.dart';

/// The confirmation of a reservation: who no longer comes, and how it went.
@freezed
abstract class Confirmation with _$Confirmation {
  const factory Confirmation({
    /// The participants who no longer come, by id.
    @Default(<int>{}) Set<int> away,
    @Default(false) bool isSubmitting,

    /// Set once confirmed: the page leaves for the payment, not for the detail.
    ReservationWithPayment? confirmed,
    String? error,
  }) = _Confirmation;
}

/// The confirmation of the reservation of the given id, on its page.
final confirmReservationProvider = StateNotifierProvider.autoDispose.family<ConfirmReservationNotifier, Confirmation, int>(
  (ref, reservationId) => ConfirmReservationNotifier(ref, reservationId),
);

class ConfirmReservationNotifier extends StateNotifier<Confirmation> {
  ConfirmReservationNotifier(this._ref, this._reservationId) : super(const Confirmation());

  final Ref _ref;
  final int _reservationId;

  /// Who comes among the participants of [reservation].
  List<Participant> coming(Reservation reservation) => [
    for (final p in reservation.participants)
      if (!state.away.contains(p.id)) p,
  ];

  /// Ticks or unticks [participant] of [reservation]; the last one who comes stays ticked.
  void toggle(Reservation reservation, Participant participant) {
    if (state.away.contains(participant.id)) {
      state = state.copyWith(away: {...state.away}..remove(participant.id));
    } else if (coming(reservation).length > 1) {
      state = state.copyWith(away: {...state.away, participant.id});
    }
  }

  /// Forgets the participants unticked who are no longer in [reservation].
  void keepParticipantsOf(Reservation reservation) {
    final away = {
      for (final id in state.away)
        if (reservation.participants.any((p) => p.id == id)) id,
    };
    if (away.length != state.away.length) state = state.copyWith(away: away);
  }

  /// Removes who no longer comes, then confirms the others: true once confirmed, [Confirmation.confirmed] then
  /// telling the payment to make; a refusal is told.
  Future<bool> confirm() async {
    final token = _ref.read(authenticationProvider)?.token;
    if (token == null || state.isSubmitting) return false;
    state = state.copyWith(isSubmitting: true, error: null);
    final service = _ref.read(reservationsServiceProvider);
    try {
      for (final id in [...state.away]) {
        await service.removeParticipant(_reservationId, id, token: token);
      }
      final confirmed = await service.confirmReservation(_reservationId, token: token);
      state = state.copyWith(isSubmitting: false, confirmed: confirmed);
      _ref.invalidate(userReservationsProvider);
      _ref.invalidate(reservationProvider);
      return true;
    } on ReservationException catch (e) {
      _ref.invalidate(reservationProvider(_reservationId));
      if (mounted) state = state.copyWith(isSubmitting: false, error: reservationErrorMessage(e));
    } catch (_) {
      if (mounted) state = state.copyWith(isSubmitting: false, error: 'Impossible de joindre le serveur. Réessayez dans un instant.');
    }
    return false;
  }
}
