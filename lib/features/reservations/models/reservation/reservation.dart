import 'package:balade/core/serializers.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reservation.freezed.dart';
part 'reservation.g.dart';

@freezed
abstract class Reservation with _$Reservation {
  const factory Reservation(
    int id, {
    @JsonKey(name: 'created_at') @DateSerializer() required DateTime createdAt,
    @JsonKey(name: 'updated_at') @DateSerializer() required DateTime updatedAt,
    @JsonKey(name: 'ramble_id') required int rambleId,
    @JsonKey(name: 'user_id') required int userId,
    @JsonKey(name: 'contact_email') required String contactEmail,
    // The booker's phone, from their profile: only in the reservations seen by the admin and the guide, null when not given
    @JsonKey(name: 'contact_phone') String? contactPhone,
    required String status,
    @JsonKey(name: 'confirmation_deadline') @DateSerializer() DateTime? confirmationDeadline,
    @JsonKey(name: 'confirmation_date') @DateSerializer() DateTime? confirmationDate,
    @JsonKey(name: 'cancellation_date') @DateSerializer() DateTime? cancellationDate,
    @JsonKey(name: 'cancellation_reason') String? cancellationReason,
    @Default(<Participant>[]) List<Participant> participants,
    // Amount in cents, computed by the API from the participants' prices
    @JsonKey(name: 'estimated_amount') @Default(0) int estimatedAmount,
    // A participant's tariff is unknown (migrated reservations): the estimated amount leaves it out
    @JsonKey(name: 'has_missing_prices') @Default(false) bool hasMissingPrices,
    @Default(<ReservationPayment>[]) List<ReservationPayment> payments,
    // After a removal or a cancellation, the booker is invited to contact the guide for a refund
    @JsonKey(name: 'has_successful_payment') @Default(false) bool hasSuccessfulPayment,
    // Amount in cents paid and kept, by card and gift voucher: the succeeded payments minus their refunds, and the
    // uses of gift vouchers minus what was recredited
    @JsonKey(name: 'amount_paid') @Default(0) int amountPaid,
    // Amount in cents left to pay: the estimated amount minus the amount paid
    @JsonKey(name: 'amount_due') @Default(0) int amountDue,
    // The amounts taken from gift vouchers to pay it
    @JsonKey(name: 'gift_voucher_uses') @Default(<ReservationGiftVoucherUse>[]) List<ReservationGiftVoucherUse> giftVoucherUses,
    // The parts of the amount paid by card, by purchased gift vouchers and by offered vouchers, in cents
    @JsonKey(name: 'amount_paid_by_card') @Default(0) int amountPaidByCard,
    @JsonKey(name: 'amount_paid_by_gift_voucher') @Default(0) int amountPaidByGiftVoucher,
    @JsonKey(name: 'amount_paid_by_offered_voucher') @Default(0) int amountPaidByOfferedVoucher,
    ReservationRambleSummary? ramble,
  }) = _Reservation;

  factory Reservation.fromJson(Map<String, Object?> json) => _$ReservationFromJson(json);
}

@freezed
abstract class Participant with _$Participant {
  const factory Participant(
    int id, {
    @JsonKey(name: 'first_name') required String firstName,
    @JsonKey(name: 'last_name') required String lastName,
    @JsonKey(name: 'price_label') @Default('') String priceLabel,
    // Amount in euros
    @JsonKey(name: 'price_amount') @Default(0.0) double priceAmount,
    // The ramble has tariffs but this participant's is unknown (migrated participants)
    @JsonKey(name: 'price_missing') @Default(false) bool priceMissing,
    @JsonKey(name: 'is_booker') @Default(false) bool isBooker,
    // Roll call, in the reservations seen by the admin and the guide: null until marked
    bool? present,
  }) = _Participant;

  factory Participant.fromJson(Map<String, Object?> json) => _$ParticipantFromJson(json);
}

@freezed
abstract class ReservationPayment with _$ReservationPayment {
  const factory ReservationPayment(
    int id, {
    @JsonKey(name: 'created_at') @DateSerializer() required DateTime createdAt,
    // Amount in cents
    required int amount,
    required String currency,
    required String status,
    @JsonKey(name: 'paid_at') @DateSerializer() DateTime? paidAt,
    @JsonKey(name: 'refunded_at') @DateSerializer() DateTime? refundedAt,
    @JsonKey(name: 'refund_amount') int? refundAmount,
  }) = _ReservationPayment;

  factory ReservationPayment.fromJson(Map<String, Object?> json) => _$ReservationPaymentFromJson(json);
}

/// An amount taken from a gift voucher to pay a reservation.
@freezed
abstract class ReservationGiftVoucherUse with _$ReservationGiftVoucherUse {
  const factory ReservationGiftVoucherUse(
    int id, {
    @JsonKey(name: 'created_at') @DateSerializer() required DateTime createdAt,
    // Code of the voucher, hidden but its last 4 characters: ****-****-****-PQRS
    required String code,
    // purchased (bon cadeau) or offered (bon offert)
    required String kind,
    // Amounts in cents: taken from the voucher, given back to it since, and kept
    required int amount,
    @JsonKey(name: 'recredited_amount') @Default(0) int recreditedAmount,
    @JsonKey(name: 'net_amount') required int netAmount,
  }) = _ReservationGiftVoucherUse;

  factory ReservationGiftVoucherUse.fromJson(Map<String, Object?> json) => _$ReservationGiftVoucherUseFromJson(json);
}

@freezed
abstract class ReservationRambleSummary with _$ReservationRambleSummary {
  const factory ReservationRambleSummary({required String title, @DateSerializer() DateTime? date, String? location}) = _ReservationRambleSummary;

  factory ReservationRambleSummary.fromJson(Map<String, Object?> json) => _$ReservationRambleSummaryFromJson(json);
}

enum ReservationStatus {
  pending,
  @JsonValue('waiting_list')
  waitingList,
  confirmed,
  cancelled;

  static ReservationStatus? tryParse(String value) {
    for (final status in values) {
      if (status.apiValue == value) return status;
    }
    return null;
  }

  String get apiValue => this == waitingList ? 'waiting_list' : name;

  String get label {
    switch (this) {
      case ReservationStatus.pending:
        return 'En attente de confirmation';
      case ReservationStatus.waitingList:
        return 'Liste d\'attente';
      case ReservationStatus.confirmed:
        return 'Confirmée';
      case ReservationStatus.cancelled:
        return 'Annulée';
    }
  }
}
