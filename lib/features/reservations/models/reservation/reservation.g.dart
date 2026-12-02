// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reservation.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Reservation _$ReservationFromJson(Map<String, dynamic> json) => _Reservation(
  (json['id'] as num).toInt(),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  rambleId: (json['ramble_id'] as num).toInt(),
  userId: (json['user_id'] as num).toInt(),
  contactEmail: json['contact_email'] as String,
  contactPhone: json['contact_phone'] as String?,
  status: json['status'] as String,
  confirmationDeadline: const DateSerializer().fromJson(
    json['confirmation_deadline'] as String?,
  ),
  confirmationDate: const DateSerializer().fromJson(
    json['confirmation_date'] as String?,
  ),
  cancellationDate: const DateSerializer().fromJson(
    json['cancellation_date'] as String?,
  ),
  cancellationReason: json['cancellation_reason'] as String?,
  participants:
      (json['participants'] as List<dynamic>?)
          ?.map((e) => Participant.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <Participant>[],
  estimatedAmount: (json['estimated_amount'] as num?)?.toInt() ?? 0,
  hasMissingPrices: json['has_missing_prices'] as bool? ?? false,
  payments:
      (json['payments'] as List<dynamic>?)
          ?.map((e) => ReservationPayment.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ReservationPayment>[],
  hasSuccessfulPayment: json['has_successful_payment'] as bool? ?? false,
  amountPaid: (json['amount_paid'] as num?)?.toInt() ?? 0,
  amountDue: (json['amount_due'] as num?)?.toInt() ?? 0,
  giftVoucherUses:
      (json['gift_voucher_uses'] as List<dynamic>?)
          ?.map(
            (e) =>
                ReservationGiftVoucherUse.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <ReservationGiftVoucherUse>[],
  amountPaidByCard: (json['amount_paid_by_card'] as num?)?.toInt() ?? 0,
  amountPaidByGiftVoucher:
      (json['amount_paid_by_gift_voucher'] as num?)?.toInt() ?? 0,
  amountPaidByOfferedVoucher:
      (json['amount_paid_by_offered_voucher'] as num?)?.toInt() ?? 0,
  ramble: json['ramble'] == null
      ? null
      : ReservationRambleSummary.fromJson(
          json['ramble'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ReservationToJson(
  _Reservation instance,
) => <String, dynamic>{
  'id': instance.id,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'ramble_id': instance.rambleId,
  'user_id': instance.userId,
  'contact_email': instance.contactEmail,
  'contact_phone': instance.contactPhone,
  'status': instance.status,
  'confirmation_deadline': const DateSerializer().toJson(
    instance.confirmationDeadline,
  ),
  'confirmation_date': const DateSerializer().toJson(instance.confirmationDate),
  'cancellation_date': const DateSerializer().toJson(instance.cancellationDate),
  'cancellation_reason': instance.cancellationReason,
  'participants': instance.participants,
  'estimated_amount': instance.estimatedAmount,
  'has_missing_prices': instance.hasMissingPrices,
  'payments': instance.payments,
  'has_successful_payment': instance.hasSuccessfulPayment,
  'amount_paid': instance.amountPaid,
  'amount_due': instance.amountDue,
  'gift_voucher_uses': instance.giftVoucherUses,
  'amount_paid_by_card': instance.amountPaidByCard,
  'amount_paid_by_gift_voucher': instance.amountPaidByGiftVoucher,
  'amount_paid_by_offered_voucher': instance.amountPaidByOfferedVoucher,
  'ramble': instance.ramble,
};

_Participant _$ParticipantFromJson(Map<String, dynamic> json) => _Participant(
  (json['id'] as num).toInt(),
  firstName: json['first_name'] as String,
  lastName: json['last_name'] as String,
  priceLabel: json['price_label'] as String? ?? '',
  priceAmount: (json['price_amount'] as num?)?.toDouble() ?? 0.0,
  priceMissing: json['price_missing'] as bool? ?? false,
  isBooker: json['is_booker'] as bool? ?? false,
  present: json['present'] as bool?,
);

Map<String, dynamic> _$ParticipantToJson(_Participant instance) =>
    <String, dynamic>{
      'id': instance.id,
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'price_label': instance.priceLabel,
      'price_amount': instance.priceAmount,
      'price_missing': instance.priceMissing,
      'is_booker': instance.isBooker,
      'present': instance.present,
    };

_ReservationPayment _$ReservationPaymentFromJson(Map<String, dynamic> json) =>
    _ReservationPayment(
      (json['id'] as num).toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
      amount: (json['amount'] as num).toInt(),
      currency: json['currency'] as String,
      status: json['status'] as String,
      paidAt: const DateSerializer().fromJson(json['paid_at'] as String?),
      refundedAt: const DateSerializer().fromJson(
        json['refunded_at'] as String?,
      ),
      refundAmount: (json['refund_amount'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ReservationPaymentToJson(_ReservationPayment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'created_at': instance.createdAt.toIso8601String(),
      'amount': instance.amount,
      'currency': instance.currency,
      'status': instance.status,
      'paid_at': const DateSerializer().toJson(instance.paidAt),
      'refunded_at': const DateSerializer().toJson(instance.refundedAt),
      'refund_amount': instance.refundAmount,
    };

_ReservationGiftVoucherUse _$ReservationGiftVoucherUseFromJson(
  Map<String, dynamic> json,
) => _ReservationGiftVoucherUse(
  (json['id'] as num).toInt(),
  createdAt: DateTime.parse(json['created_at'] as String),
  code: json['code'] as String,
  kind: json['kind'] as String,
  amount: (json['amount'] as num).toInt(),
  recreditedAmount: (json['recredited_amount'] as num?)?.toInt() ?? 0,
  netAmount: (json['net_amount'] as num).toInt(),
);

Map<String, dynamic> _$ReservationGiftVoucherUseToJson(
  _ReservationGiftVoucherUse instance,
) => <String, dynamic>{
  'id': instance.id,
  'created_at': instance.createdAt.toIso8601String(),
  'code': instance.code,
  'kind': instance.kind,
  'amount': instance.amount,
  'recredited_amount': instance.recreditedAmount,
  'net_amount': instance.netAmount,
};

_ReservationRambleSummary _$ReservationRambleSummaryFromJson(
  Map<String, dynamic> json,
) => _ReservationRambleSummary(
  title: json['title'] as String,
  date: const DateSerializer().fromJson(json['date'] as String?),
  location: json['location'] as String?,
);

Map<String, dynamic> _$ReservationRambleSummaryToJson(
  _ReservationRambleSummary instance,
) => <String, dynamic>{
  'title': instance.title,
  'date': const DateSerializer().toJson(instance.date),
  'location': instance.location,
};
