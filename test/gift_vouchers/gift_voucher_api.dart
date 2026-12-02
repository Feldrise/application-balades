import 'dart:convert';

import 'package:http/http.dart' as http;

import '../management/management_app.dart';

/// A gift voucher as the API looks it up.
Map<String, Object?> voucherBalance(
  String code, {
  int initialAmount = 5000,
  int balance = 5000,
  String expiresAt = '2027-11-30T15:00:00+01:00',
  String status = 'active',
}) => {'code': code, 'initial_amount': initialAmount, 'balance': balance, 'expires_at': expiresAt, 'status': status};

/// A gift voucher as its collector sees it.
Map<String, Object?> managedVoucher(
  int id,
  String code, {
  String kind = 'purchased',
  int initialAmount = 5000,
  int? balance,
  String status = 'active',
  String expiresAt = '2027-11-30T15:00:00+01:00',
  String? buyerEmail,
  String? recipientEmail,
  String? cancellationReason,
  List<Map<String, Object?>> uses = const [],
}) => {
  'id': id,
  'code': code,
  'kind': kind,
  'initial_amount': initialAmount,
  'balance': balance ?? initialAmount,
  'issued_at': '2026-11-30T15:00:00+01:00',
  'expires_at': expiresAt,
  'status': status,
  'cancelled_at': cancellationReason == null ? null : '2026-12-01T10:00:00+01:00',
  'cancellation_reason': cancellationReason,
  'collector_guide_id': 7,
  'buyer_name': kind == 'purchased' ? 'Alice Martin' : null,
  'buyer_email': kind == 'purchased' ? (buyerEmail ?? 'alice@example.com') : null,
  'recipient_email': kind == 'offered' ? (recipientEmail ?? 'winner@example.com') : null,
  'internal_reason': kind == 'offered' ? 'Jeu concours' : null,
  'beneficiary_name': null,
  'message': null,
  'uses': uses,
};

/// A use of a gift voucher, as its collector sees it.
Map<String, Object?> managedUse(
  int id, {
  int amount = 2400,
  int recredited = 0,
  String rambleTitle = 'Champignons de Paimpont',
  String guideName = 'Val Morin',
}) => {
  'id': id,
  'created_at': '2026-12-02T10:00:00+01:00',
  'reservation_id': 40 + id,
  'ramble_id': 1,
  'ramble_title': rambleTitle,
  'ramble_date': '2026-12-14T10:00:00+01:00',
  'guide_id': 8,
  'guide_name': guideName,
  'amount': amount,
  'recredited_amount': recredited,
  'net_amount': amount - recredited,
};

/// A line of what a collector owes a guide: a use ([kind] use) or a recredit of a use settled ([kind] adjustment, of a
/// negative [amount]).
Map<String, Object?> debtLine(
  int id, {
  String kind = 'use',
  int amount = 2500,
  String rambleTitle = 'Champignons de Paimpont',
  String code = 'ABCD-EFGH-JKMN-PQRS',
}) => {
  'kind': kind,
  'id': id,
  'use_id': kind == 'use' ? id : 100 + id,
  'created_at': '2026-12-02T10:00:00+01:00',
  'code': code,
  'reservation_id': 40 + id,
  'ramble_id': 1,
  'ramble_title': rambleTitle,
  'ramble_date': '2026-12-14T10:00:00+01:00',
  'amount': amount,
};

/// What the collector [collectorName] owes the guide [guideName], the total of its [lines].
Map<String, Object?> guideBalance(
  int guideId,
  String guideName,
  List<Map<String, Object?>> lines, {
  int collectorId = 7,
  String collectorName = 'Vera Lemoine',
}) => {
  'collector_guide_id': collectorId,
  'collector_name': collectorName,
  'guide_id': guideId,
  'guide_name': guideName,
  'total': lines.fold<int>(0, (total, line) => total + (line['amount']! as int)),
  'lines': lines,
};

/// A payout of the collector Vera to the guide [guideName].
Map<String, Object?> payout(
  int id, {
  int guideId = 8,
  String guideName = 'Val Morin',
  String paidOn = '2026-12-01',
  int amount = 2500,
  bool cancelled = false,
  List<Map<String, Object?>>? lines,
}) => {
  'id': id,
  'created_at': '${paidOn}T10:00:00+01:00',
  'collector_guide_id': 7,
  'collector_name': 'Vera Lemoine',
  'guide_id': guideId,
  'guide_name': guideName,
  'paid_on': paidOn,
  'amount': amount,
  'cancelled_at': cancelled ? '2026-12-03T10:00:00+01:00' : null,
  'lines': lines ?? [debtLine(90 + id, amount: amount)],
};

/// The fake API with the gift voucher routes: availability, purchase, lookup and collector, and the management of the
/// vouchers by their collector.
class GiftVoucherApi extends FakeApi {
  GiftVoucherApi({
    this.available = true,
    List<Map<String, Object?>> vouchers = const [],
    this.purchaseRefusal,
    this.lookupRefusal,
    this.collectorId,
    this.collectorRefusal,
    this.access = const {'manage': false, 'offer': false},
    List<Map<String, Object?>> managed = const [],
    this.offerRefusal,
    Map<String, Object?>? debts,
    List<Map<String, Object?>> payouts = const [],
    this.payoutRefusal,
    this.owed,
    this.ramblesFail = false,
    super.rambles,
    super.guides,
    super.myGuide,
  }) : managed = [...managed],
       debts = debts ?? {'debts': [], 'offered': []},
       payouts = [...payouts],
       vouchers = {for (final v in vouchers) _normalized(v['code']! as String): v};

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

  /// What the signed-in account can do with the vouchers.
  Map<String, Object?> access;

  /// The vouchers the signed-in account manages, newest first.
  final List<Map<String, Object?>> managed;

  /// When set, the API refuses the offer with this answer.
  http.Response? offerRefusal;

  /// The bodies of the offers sent.
  final List<Map<String, Object?>> offers = [];

  /// The cancellations sent, as (voucher id, reason).
  final List<(int, String)> cancellations = [];

  /// What the collectors the account sees owe the guides.
  Map<String, Object?> debts;

  /// The payouts the account sees, latest first; a payout recorded is added, a cancellation marks it.
  final List<Map<String, Object?>> payouts;

  /// When set, the API refuses the payout with this answer.
  http.Response? payoutRefusal;

  /// The bodies of the payouts sent.
  final List<Map<String, Object?>> payoutsSent = [];

  /// The ids of the payouts cancelled.
  final List<int> payoutCancellations = [];

  /// What the guide of the account is owed; null answers 403 (not a guide).
  Map<String, Object?>? owed;

  /// When true, the list of the balades fails, as when the server cannot be reached.
  bool ramblesFail;

  /// The bodies of the purchases sent.
  final List<Map<String, Object?>> purchases = [];

  /// The bodies of the lookups sent.
  final List<Map<String, Object?>> lookups = [];

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (ramblesFail && request.method == 'GET' && path.endsWith('/rambles')) return http.Response('{"error":"unavailable"}', 503);
    if (!path.contains('/gift-vouchers')) return super.handle(request);
    requests.add(request);

    if (path.endsWith('/gift-vouchers/availability')) return json({'available': available});
    if (path.endsWith('/gift-vouchers/access')) return json(access);
    if (request.method == 'GET' && path.endsWith('/gift-vouchers')) {
      final query = request.url.queryParameters;
      final search = (query['search'] ?? '').toLowerCase();
      return json([
        for (final v in managed)
          if ((query['status'] ?? '').isEmpty || v['status'] == query['status'])
            if ((query['kind'] ?? '').isEmpty || v['kind'] == query['kind'])
              if (search.isEmpty || jsonEncode(v).toLowerCase().contains(search)) v,
      ]);
    }
    if (path.endsWith('/gift-vouchers/debts')) return json(debts);
    if (path.endsWith('/gift-vouchers/owed')) return owed == null ? refusal(403, 'forbidden') : json(owed!);
    if (request.method == 'GET' && path.endsWith('/gift-vouchers/payouts')) return json(payouts);
    if (request.method == 'POST' && path.endsWith('/gift-vouchers/payouts')) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      payoutsSent.add(body);
      if (payoutRefusal != null) return payoutRefusal!;
      final recorded = payout(200 + payoutsSent.length, guideId: body['guide_id']! as int, paidOn: body['paid_on']! as String);
      payouts.insert(0, recorded);
      return json(recorded, status: 201);
    }
    final cancelledPayout = RegExp(r'/gift-vouchers/payouts/(\d+)/cancel$').firstMatch(path);
    if (cancelledPayout != null) {
      final id = int.parse(cancelledPayout.group(1)!);
      payoutCancellations.add(id);
      final index = payouts.indexWhere((p) => p['id'] == id);
      payouts[index] = {...payouts[index], 'cancelled_at': '2026-12-05T10:00:00+01:00'};
      return json(payouts[index]);
    }
    if (request.method == 'POST' && path.endsWith('/gift-vouchers/offered')) {
      final body = jsonDecode(request.body) as Map<String, Object?>;
      offers.add(body);
      if (offerRefusal != null) return offerRefusal!;
      final voucher = managedVoucher(
        100 + offers.length,
        'OFRT-ABCD-EFGH-JKMN',
        kind: 'offered',
        initialAmount: body['amount']! as int,
        recipientEmail: body['recipient_email']! as String,
      );
      managed.insert(0, voucher);
      return json(voucher, status: 201);
    }
    final cancelled = RegExp(r'/gift-vouchers/(\d+)/cancel$').firstMatch(path);
    if (cancelled != null) {
      final id = int.parse(cancelled.group(1)!);
      final reason = (jsonDecode(request.body) as Map<String, Object?>)['reason']! as String;
      cancellations.add((id, reason));
      final index = managed.indexWhere((v) => v['id'] == id);
      managed[index] = {...managed[index], 'status': 'cancelled', 'balance': 0, 'cancellation_reason': reason, 'cancelled_at': '2026-12-01T10:00:00+01:00'};
      return json(managed[index]);
    }
    final detail = RegExp(r'/gift-vouchers/(\d+)$').firstMatch(path);
    if (detail != null) {
      final voucher = managed.where((v) => '${v['id']}' == detail.group(1)).firstOrNull;
      return voucher == null ? refusal(404, 'not_found') : json(voucher);
    }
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

http.Response json(Object body, {int status = 200}) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json; charset=utf-8'});

/// A business refusal of the API.
http.Response refusal(int status, String reason) => json({'status': reason, 'reason': reason, 'error': reason}, status: status);
