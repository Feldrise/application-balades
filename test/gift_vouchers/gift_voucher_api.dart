import 'dart:convert';

import 'package:http/http.dart' as http;

import '../management/management_app.dart';

/// A gift voucher as the API looks it up.
Map<String, Object?> voucherBalance(String code, {int initialAmount = 5000, int balance = 5000, String expiresAt = '2027-11-30T15:00:00+01:00', String status = 'active'}) => {
  'code': code,
  'initial_amount': initialAmount,
  'balance': balance,
  'expires_at': expiresAt,
  'status': status,
};

/// The fake API with the gift voucher routes: availability, purchase, lookup and collector.
class GiftVoucherApi extends FakeApi {
  GiftVoucherApi({
    this.available = true,
    List<Map<String, Object?>> vouchers = const [],
    this.purchaseRefusal,
    this.lookupRefusal,
    this.collectorId,
    this.collectorRefusal,
    super.rambles,
    super.guides,
  }) : vouchers = {for (final v in vouchers) _normalized(v['code']! as String): v};

  bool available;

  /// The vouchers that exist, by normalized code.
  final Map<String, Map<String, Object?>> vouchers;

  /// When set, the API refuses the purchase with this answer.
  http.Response? purchaseRefusal;

  /// When set, the API refuses every lookup with this answer.
  http.Response? lookupRefusal;

  /// The guide designated as the collector.
  int? collectorId;

  /// When set, the API refuses the designation of the collector with this answer.
  http.Response? collectorRefusal;

  /// The bodies of the purchases sent.
  final List<Map<String, Object?>> purchases = [];

  /// The bodies of the lookups sent.
  final List<Map<String, Object?>> lookups = [];

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (!path.contains('/gift-vouchers')) return super.handle(request);
    requests.add(request);

    if (path.endsWith('/gift-vouchers/availability')) return json({'available': available});
    if (path.endsWith('/gift-vouchers/purchases')) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      purchases.add(body);
      if (purchaseRefusal != null) return purchaseRefusal!;
      return json({
        'payment': {'id': 31, 'amount': body['amount'], 'status': 'pending', 'guide_id': 7},
        'client_secret': 'pi_test_31_secret',
        'publishable_key': 'pk_test_vera',
      }, status: 201);
    }
    if (path.endsWith('/gift-vouchers/lookup')) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      lookups.add(body);
      if (lookupRefusal != null) return lookupRefusal!;
      final voucher = vouchers[_normalized(body['code']! as String)];
      return voucher == null ? refusal(404, 'gift_voucher_unknown') : json(voucher);
    }
    if (path.endsWith('/gift-vouchers/collector')) {
      if (request.method == 'PUT') {
        if (collectorRefusal != null) return collectorRefusal!;
        collectorId = (jsonDecode(request.body) as Map<String, Object?>)['guide_id'] as int?;
      }
      return json({'guide_id': collectorId});
    }
    return http.Response('{"error":"not faked: $path"}', 404);
  }

  static String _normalized(String code) => code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
}

http.Response json(Object body, {int status = 200}) => http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json; charset=utf-8'});

/// A business refusal of the API.
http.Response refusal(int status, String reason) => json({'status': reason, 'reason': reason, 'error': reason}, status: status);
