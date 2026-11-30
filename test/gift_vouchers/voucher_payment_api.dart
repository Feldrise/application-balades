import 'dart:convert';

import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:http/http.dart' as http;

import '../reservations/booker_app.dart';
import 'gift_voucher_api.dart';

/// The confirmed reservation 12 of the booker, of 18,50 €, nothing paid yet.
Map<String, Object?> confirmedReservation() => bookerReservation(status: 'confirmed');

/// A use of a gift voucher, as the reservation shows it.
Map<String, Object?> voucherUse(String code, int amount, {String kind = 'purchased', int recredited = 0}) => {
  'id': code.hashCode,
  'created_at': '2026-11-29T10:00:00Z',
  'code': '****-****-****-${code.substring(code.length - 4)}',
  'kind': kind,
  'amount': amount,
  'recredited_amount': recredited,
  'net_amount': amount - recredited,
};

/// The fake API of a booker paying their reservation 12 with gift vouchers and by card, as the API does: each
/// voucher pays the least of its balance and the amount due, the rest is a new payment by card.
class VoucherPaymentApi extends BookerApi {
  VoucherPaymentApi({Ramble? ramble, Map<String, Object?>? reservation, Map<String, int> balances = const {}, this.refusals = const {}})
    : balances = {...balances},
      super(ramble: ramble ?? publicBalade(), bookings: [reservation ?? confirmedReservation()]);

  /// The balances of the vouchers, by code as typed in the tests.
  final Map<String, int> balances;

  /// The refusals of the codes, by code, as (status, reason).
  final Map<String, (int, String)> refusals;

  /// The codes used, normalized.
  final List<String> used = [];

  int _payments = 0;

  Map<String, Object?> get _reservation => bookings.first;

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (request.method == 'PUT' && path.endsWith('/reservations/12/confirm')) {
      requests.add(request);
      return json({..._reservation, 'payment': _paymentOf(_reservation['amount_due']! as int), 'payment_unavailable': false});
    }
    final preview = path.endsWith('/reservations/12/gift-vouchers/preview');
    if (request.method == 'POST' && (preview || path.endsWith('/reservations/12/gift-vouchers'))) {
      requests.add(request);
      final code = (jsonDecode(request.body) as Map<String, Object?>)['code']! as String;
      final typed = balances.keys.followedBy(refusals.keys).where((c) => _normalized(c) == _normalized(code)).firstOrNull;
      final refused = refusals[typed];
      if (refused != null) return refusal(refused.$1, refused.$2);
      if (typed == null) return refusal(404, 'gift_voucher_unknown');

      final due = _reservation['amount_due']! as int;
      final amount = balances[typed]! < due ? balances[typed]! : due;
      final use = {'code': _display(typed), 'amount': amount, 'voucher_balance': balances[typed]! - amount, 'amount_due': due - amount};
      if (preview) return json(use);

      used.add(_normalized(typed));
      balances[typed] = balances[typed]! - amount;
      bookings[0] = {
        ..._reservation,
        'amount_due': due - amount,
        'amount_paid': (_reservation['amount_paid']! as int) + amount,
        'amount_paid_by_gift_voucher': ((_reservation['amount_paid_by_gift_voucher'] as int?) ?? 0) + amount,
        'has_successful_payment': true,
        'gift_voucher_uses': [...((_reservation['gift_voucher_uses'] as List?) ?? const []), voucherUse(_normalized(typed), amount)],
      };
      return json({..._reservation, 'payment': due - amount > 0 ? _paymentOf(due - amount) : null, 'payment_unavailable': false, 'gift_voucher_use': use});
    }
    return super.handle(request);
  }

  Map<String, Object?> _paymentOf(int amount) {
    _payments++;
    return {
      'payment': {'id': 40 + _payments, 'amount': amount, 'status': 'pending', 'guide_id': 7},
      'client_secret': 'pi_test_${40 + _payments}_secret',
      'publishable_key': 'pk_test_vera',
    };
  }

  static String _normalized(String code) => code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  static String _display(String code) {
    final normalized = _normalized(code);
    return [for (var i = 0; i < normalized.length; i += 4) normalized.substring(i, i + 4 > normalized.length ? normalized.length : i + 4)].join('-');
  }
}
