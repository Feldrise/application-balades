import 'dart:convert';

import 'package:balade/core/constants.dart';
import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// A request on gift vouchers refused by the API, with its machine-readable reason when it has one.
class GiftVoucherException implements Exception {
  const GiftVoucherException(this.message, {this.reason, this.statusCode});

  final String message;
  final String? reason;

  /// The HTTP status of the refusal, null when the API could not be reached.
  final int? statusCode;

  @override
  String toString() => message;
}

/// What anyone with its code learns of a gift voucher.
class GiftVoucherBalance {
  const GiftVoucherBalance({required this.code, required this.initialAmount, required this.balance, required this.expiresAt, required this.status});

  factory GiftVoucherBalance.fromJson(Map<String, Object?> json) => GiftVoucherBalance(
    code: json['code']! as String,
    initialAmount: (json['initial_amount']! as num).toInt(),
    balance: (json['balance']! as num).toInt(),
    expiresAt: DateTime.parse(json['expires_at']! as String),
    status: json['status']! as String,
  );

  /// The code, in groups separated by dashes.
  final String code;

  /// Amounts in cents.
  final int initialAmount;
  final int balance;
  final DateTime expiresAt;

  /// active, expired, exhausted or cancelled.
  final String status;
}

/// What the signed-in account can do with the gift vouchers.
class GiftVoucherAccess {
  const GiftVoucherAccess({this.manage = false, this.offer = false});

  factory GiftVoucherAccess.fromJson(Map<String, Object?> json) => GiftVoucherAccess(manage: json['manage'] == true, offer: json['offer'] == true);

  /// Sees and cancels vouchers: an admin managing the payments all of them, a collector, current or former, his own.
  final bool manage;

  /// Offers vouchers: an admin managing the payments, or the current collector.
  final bool offer;
}

/// A use of a gift voucher, as its collector sees it.
class ManagedGiftVoucherUse {
  const ManagedGiftVoucherUse({
    required this.id,
    required this.createdAt,
    required this.reservationId,
    required this.rambleTitle,
    required this.rambleDate,
    required this.guideName,
    required this.amount,
    required this.recreditedAmount,
    required this.netAmount,
  });

  factory ManagedGiftVoucherUse.fromJson(Map<String, Object?> json) => ManagedGiftVoucherUse(
    id: (json['id']! as num).toInt(),
    createdAt: DateTime.parse(json['created_at']! as String),
    reservationId: (json['reservation_id']! as num).toInt(),
    rambleTitle: (json['ramble_title'] as String?) ?? '',
    rambleDate: json['ramble_date'] == null ? null : DateTime.parse(json['ramble_date']! as String),
    guideName: (json['guide_name'] as String?) ?? '',
    amount: (json['amount']! as num).toInt(),
    recreditedAmount: (json['recredited_amount'] as num?)?.toInt() ?? 0,
    netAmount: (json['net_amount']! as num).toInt(),
  );

  final int id;
  final DateTime createdAt;
  final int reservationId;
  final String rambleTitle;
  final DateTime? rambleDate;

  /// The guide the use is owed to: the paying guide of the balade when the voucher was used.
  final String guideName;

  /// Amounts in cents: taken from the voucher, given back to it since, and kept.
  final int amount;
  final int recreditedAmount;
  final int netAmount;
}

/// A gift voucher as its collector sees it.
class ManagedGiftVoucher {
  const ManagedGiftVoucher({
    required this.id,
    required this.code,
    required this.kind,
    required this.initialAmount,
    required this.balance,
    required this.issuedAt,
    required this.expiresAt,
    required this.status,
    this.cancellationReason,
    this.buyerName,
    this.buyerEmail,
    this.recipientEmail,
    this.internalReason,
    this.beneficiaryName,
    this.message,
    this.uses = const [],
  });

  factory ManagedGiftVoucher.fromJson(Map<String, Object?> json) => ManagedGiftVoucher(
    id: (json['id']! as num).toInt(),
    code: json['code']! as String,
    kind: json['kind']! as String,
    initialAmount: (json['initial_amount']! as num).toInt(),
    balance: (json['balance']! as num).toInt(),
    issuedAt: DateTime.parse(json['issued_at']! as String),
    expiresAt: DateTime.parse(json['expires_at']! as String),
    status: json['status']! as String,
    cancellationReason: json['cancellation_reason'] as String?,
    buyerName: json['buyer_name'] as String?,
    buyerEmail: json['buyer_email'] as String?,
    recipientEmail: json['recipient_email'] as String?,
    internalReason: json['internal_reason'] as String?,
    beneficiaryName: json['beneficiary_name'] as String?,
    message: json['message'] as String?,
    uses: [for (final use in (json['uses'] as List?) ?? const []) ManagedGiftVoucherUse.fromJson(use as Map<String, Object?>)],
  );

  final int id;

  /// The code, in groups separated by dashes.
  final String code;

  /// purchased or offered.
  final String kind;

  /// Amounts in cents.
  final int initialAmount;
  final int balance;
  final DateTime issuedAt;
  final DateTime expiresAt;

  /// active, expired, exhausted or cancelled.
  final String status;
  final String? cancellationReason;

  /// The buyer of a purchased voucher.
  final String? buyerName;
  final String? buyerEmail;

  /// The recipient of an offered voucher, and why it was offered.
  final String? recipientEmail;
  final String? internalReason;

  final String? beneficiaryName;
  final String? message;
  final List<ManagedGiftVoucherUse> uses;

  /// The buyer's email of a purchased voucher, the recipient's of an offered one.
  String? get email => kind == 'offered' ? recipientEmail : buyerEmail;
}

/// A line of what a collector owes a guide: a use of a bought voucher on a balade of the guide, or an adjustment, a
/// recredit of a use already paid out, of a negative amount.
class GiftVoucherDebtLine {
  const GiftVoucherDebtLine({
    required this.kind,
    required this.id,
    required this.createdAt,
    required this.code,
    required this.rambleTitle,
    required this.rambleDate,
    required this.amount,
  });

  factory GiftVoucherDebtLine.fromJson(Map<String, Object?> json) => GiftVoucherDebtLine(
    kind: json['kind']! as String,
    id: (json['id']! as num).toInt(),
    createdAt: DateTime.parse(json['created_at']! as String),
    code: (json['code'] as String?) ?? '',
    rambleTitle: (json['ramble_title'] as String?) ?? '',
    rambleDate: json['ramble_date'] == null ? null : DateTime.parse(json['ramble_date']! as String),
    amount: (json['amount']! as num).toInt(),
  );

  /// use or adjustment.
  final String kind;

  /// The id of the use, or of the recredit of an adjustment.
  final int id;
  final DateTime createdAt;

  /// The code of the voucher, in groups separated by dashes.
  final String code;
  final String rambleTitle;
  final DateTime? rambleDate;

  /// In cents, negative for an adjustment.
  final int amount;

  bool get isAdjustment => kind == 'adjustment';
}

/// What a collector owes a guide, or what offered vouchers paid him.
class GiftVoucherGuideBalance {
  const GiftVoucherGuideBalance({
    required this.collectorGuideId,
    required this.collectorName,
    required this.guideId,
    required this.guideName,
    required this.total,
    required this.lines,
  });

  factory GiftVoucherGuideBalance.fromJson(Map<String, Object?> json) => GiftVoucherGuideBalance(
    collectorGuideId: (json['collector_guide_id']! as num).toInt(),
    collectorName: (json['collector_name'] as String?) ?? '',
    guideId: (json['guide_id']! as num).toInt(),
    guideName: (json['guide_name'] as String?) ?? '',
    total: (json['total']! as num).toInt(),
    lines: [for (final line in (json['lines'] as List?) ?? const []) GiftVoucherDebtLine.fromJson(line as Map<String, Object?>)],
  );

  final int collectorGuideId;
  final String collectorName;
  final int guideId;
  final String guideName;

  /// In cents: negative when recredits of uses paid out outweigh the uses due.
  final int total;
  final List<GiftVoucherDebtLine> lines;
}

List<GiftVoucherGuideBalance> _balances(Object? json) => [for (final balance in (json as List?) ?? const []) GiftVoucherGuideBalance.fromJson(balance as Map<String, Object?>)];

/// What the collectors owe the guides, and apart what offered vouchers paid them, never owed.
class GiftVoucherDebts {
  const GiftVoucherDebts({required this.debts, required this.offered});

  factory GiftVoucherDebts.fromJson(Map<String, Object?> json) => GiftVoucherDebts(debts: _balances(json['debts']), offered: _balances(json['offered']));

  final List<GiftVoucherGuideBalance> debts;
  final List<GiftVoucherGuideBalance> offered;
}

/// A transfer, made outside the platform, from a collector to a guide, with the lines it settled.
class GiftVoucherPayout {
  const GiftVoucherPayout({
    required this.id,
    required this.collectorGuideId,
    required this.collectorName,
    required this.guideId,
    required this.guideName,
    required this.paidOn,
    required this.amount,
    required this.cancelledAt,
    required this.lines,
  });

  factory GiftVoucherPayout.fromJson(Map<String, Object?> json) => GiftVoucherPayout(
    id: (json['id']! as num).toInt(),
    collectorGuideId: (json['collector_guide_id']! as num).toInt(),
    collectorName: (json['collector_name'] as String?) ?? '',
    guideId: (json['guide_id']! as num).toInt(),
    guideName: (json['guide_name'] as String?) ?? '',
    paidOn: DateTime.parse(json['paid_on']! as String),
    amount: (json['amount']! as num).toInt(),
    cancelledAt: json['cancelled_at'] == null ? null : DateTime.parse(json['cancelled_at']! as String),
    lines: [for (final line in (json['lines'] as List?) ?? const []) GiftVoucherDebtLine.fromJson(line as Map<String, Object?>)],
  );

  final int id;
  final int collectorGuideId;
  final String collectorName;
  final int guideId;
  final String guideName;

  /// The day of the transfer.
  final DateTime paidOn;

  /// In cents.
  final int amount;
  final DateTime? cancelledAt;
  final List<GiftVoucherDebtLine> lines;

  bool get isCancelled => cancelledAt != null;
}

/// What a guide is owed for the gift vouchers used on his balades.
class GiftVoucherOwed {
  const GiftVoucherOwed({required this.due, required this.payouts, required this.offered});

  factory GiftVoucherOwed.fromJson(Map<String, Object?> json) => GiftVoucherOwed(
    due: _balances(json['due']),
    payouts: [for (final payout in (json['payouts'] as List?) ?? const []) GiftVoucherPayout.fromJson(payout as Map<String, Object?>)],
    offered: _balances(json['offered']),
  );

  /// What each collector owes him, not paid out yet.
  final List<GiftVoucherGuideBalance> due;

  /// The payouts made to him, latest first.
  final List<GiftVoucherPayout> payouts;

  /// What offered vouchers paid him, never owed.
  final List<GiftVoucherGuideBalance> offered;
}

/// The gift vouchers on the API: their purchase and lookup, without account, and the designation of their collector.
class GiftVouchersService {
  GiftVouchersService({http.Client? client, String? baseUrl}) : _client = client ?? http.Client(), _serviceUrl = '${baseUrl ?? kApiBaseUrl}/gift-vouchers';

  final http.Client _client;
  final String _serviceUrl;

  /// Whether gift vouchers can be bought: a collector with online payment is designated.
  Future<bool> isAvailable() async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/availability'), headers: _headers(null)));
    return (_decode(response, 200) as Map<String, Object?>)['available'] == true;
  }

  /// Prepares the card payment of a voucher of [amount] cents on the Stripe of the collector. With [newsletter], the
  /// buyer is subscribed to the newsletter once the payment is confirmed.
  Future<PaymentToMake> purchase({
    required String buyerName,
    required String buyerEmail,
    required int amount,
    String? beneficiaryName,
    String? message,
    bool newsletter = false,
  }) async {
    final response = await _send(
      () => _client.post(
        Uri.parse('$_serviceUrl/purchases'),
        headers: _headers(null),
        body: jsonEncode({
          'buyer_name': buyerName,
          'buyer_email': buyerEmail,
          'amount': amount,
          if (beneficiaryName != null && beneficiaryName.isNotEmpty) 'beneficiary_name': beneficiaryName,
          if (message != null && message.isNotEmpty) 'message': message,
          'newsletter': newsletter,
        }),
      ),
    );
    return PaymentToMake.fromJson(_decode(response, 201) as Map<String, Object?>);
  }

  /// The voucher of [code], as typed: its case, spaces and dashes do not matter.
  Future<GiftVoucherBalance> lookup(String code) async {
    final response = await _send(() => _client.post(Uri.parse('$_serviceUrl/lookup'), headers: _headers(null), body: jsonEncode({'code': code})));
    return GiftVoucherBalance.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  /// The guide who collects the sales of gift vouchers, null when none is designated.
  Future<int?> collector({required String token}) async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/collector'), headers: _headers(token)));
    return ((_decode(response, 200) as Map<String, Object?>)['guide_id'] as num?)?.toInt();
  }

  /// Designates [guideId] as the collector, or none when null.
  Future<void> setCollector(int? guideId, {required String token}) async {
    final response = await _send(() => _client.put(Uri.parse('$_serviceUrl/collector'), headers: _headers(token), body: jsonEncode({'guide_id': guideId})));
    _decode(response, 200);
  }

  /// What the signed-in account can do with the vouchers.
  Future<GiftVoucherAccess> access({required String token}) async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/access'), headers: _headers(token)));
    return GiftVoucherAccess.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  /// The vouchers the account manages, newest first, found by part of their code or email, their [status] and [kind].
  Future<List<ManagedGiftVoucher>> list({required String token, String search = '', String? status, String? kind}) async {
    final query = {if (search.trim().isNotEmpty) 'search': search.trim(), 'status': ?status, 'kind': ?kind};
    final response = await _send(() => _client.get(Uri.parse(_serviceUrl).replace(queryParameters: query.isEmpty ? null : query), headers: _headers(token)));
    return [for (final voucher in _decode(response, 200) as List) ManagedGiftVoucher.fromJson(voucher as Map<String, Object?>)];
  }

  /// The voucher [id], with its uses.
  Future<ManagedGiftVoucher> voucher(int id, {required String token}) async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/$id'), headers: _headers(token)));
    return ManagedGiftVoucher.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  /// Offers a voucher of [amount] cents, emailed to [recipientEmail] with its code and the printable voucher.
  Future<ManagedGiftVoucher> offer({required String token, required int amount, required String recipientEmail, String? beneficiaryName, String? message, String? internalReason}) async {
    final response = await _send(
      () => _client.post(
        Uri.parse('$_serviceUrl/offered'),
        headers: _headers(token),
        body: jsonEncode({
          'amount': amount,
          'recipient_email': recipientEmail,
          if (beneficiaryName != null && beneficiaryName.isNotEmpty) 'beneficiary_name': beneficiaryName,
          if (message != null && message.isNotEmpty) 'message': message,
          if (internalReason != null && internalReason.isNotEmpty) 'internal_reason': internalReason,
        }),
      ),
    );
    return ManagedGiftVoucher.fromJson(_decode(response, 201) as Map<String, Object?>);
  }

  /// Cancels the voucher [id] with [reason]: its balance goes to 0, its uses stay due.
  Future<ManagedGiftVoucher> cancel(int id, {required String reason, required String token}) async {
    final response = await _send(() => _client.post(Uri.parse('$_serviceUrl/$id/cancel'), headers: _headers(token), body: jsonEncode({'reason': reason})));
    return ManagedGiftVoucher.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  /// What the collectors the account sees owe each guide, and apart what offered vouchers paid them.
  Future<GiftVoucherDebts> debts({required String token}) async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/debts'), headers: _headers(token)));
    return GiftVoucherDebts.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  /// The payouts of the collectors the account sees, cancelled ones included, latest first.
  Future<List<GiftVoucherPayout>> payouts({required String token}) async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/payouts'), headers: _headers(token)));
    return [for (final payout in _decode(response, 200) as List) GiftVoucherPayout.fromJson(payout as Map<String, Object?>)];
  }

  /// Records the payout of [collectorGuideId] to [guideId] on [paidOn], settling the uses [useIds] and the adjustments
  /// [adjustmentIds].
  Future<GiftVoucherPayout> payOut({
    required String token,
    required int collectorGuideId,
    required int guideId,
    required DateTime paidOn,
    required List<int> useIds,
    required List<int> adjustmentIds,
  }) async {
    final day = '${paidOn.year.toString().padLeft(4, '0')}-${paidOn.month.toString().padLeft(2, '0')}-${paidOn.day.toString().padLeft(2, '0')}';
    final response = await _send(
      () => _client.post(
        Uri.parse('$_serviceUrl/payouts'),
        headers: _headers(token),
        body: jsonEncode({'collector_guide_id': collectorGuideId, 'guide_id': guideId, 'paid_on': day, 'use_ids': useIds, 'adjustment_ids': adjustmentIds}),
      ),
    );
    return GiftVoucherPayout.fromJson(_decode(response, 201) as Map<String, Object?>);
  }

  /// Cancels the payout [id]: the lines it settled are due again.
  Future<GiftVoucherPayout> cancelPayout(int id, {required String token}) async {
    final response = await _send(() => _client.post(Uri.parse('$_serviceUrl/payouts/$id/cancel'), headers: _headers(token)));
    return GiftVoucherPayout.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  /// What the guide of the account is owed, what was paid out to him, and what offered vouchers paid him.
  Future<GiftVoucherOwed> owed({required String token}) async {
    final response = await _send(() => _client.get(Uri.parse('$_serviceUrl/owed'), headers: _headers(token)));
    return GiftVoucherOwed.fromJson(_decode(response, 200) as Map<String, Object?>);
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on Exception catch (e) {
      throw GiftVoucherException('The API could not be reached: $e');
    }
  }

  Object? _decode(http.Response response, int expected) {
    if (response.statusCode != expected) throw _exceptionFrom(response);
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  GiftVoucherException _exceptionFrom(http.Response response) {
    Map<String, Object?> body = const {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, Object?>) body = decoded;
    } catch (_) {
      // Not a JSON error body: the status code tells enough.
    }
    return GiftVoucherException((body['error'] as String?) ?? 'Gift vouchers request failed (${response.statusCode})', reason: body['reason'] as String?, statusCode: response.statusCode);
  }

  Map<String, String> _headers(String? token) => {'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'};
}

final giftVouchersServiceProvider = Provider<GiftVouchersService>((ref) => GiftVouchersService());

/// What the signed-in account can do with the gift vouchers: nothing when signed out or when the API cannot tell.
final giftVoucherAccessProvider = FutureProvider<GiftVoucherAccess>((ref) async {
  final token = ref.watch(authenticationProvider)?.token;
  if (token == null) return const GiftVoucherAccess();
  try {
    return await ref.watch(giftVouchersServiceProvider).access(token: token);
  } on GiftVoucherException {
    return const GiftVoucherAccess();
  }
});

/// « Valable », « Expiré », « Épuisé » or « Annulé ».
String giftVoucherStatusLabel(String status) => switch (status) {
  'expired' => 'Expiré',
  'exhausted' => 'Épuisé',
  'cancelled' => 'Annulé',
  _ => 'Valable',
};

/// The lengths the API accepts for the texts printed on the voucher, for it to fit its single page.
const giftVoucherNameMaxLength = 60;
const giftVoucherMessageMaxLength = 300;

/// The text field the API refused as too long to fit the printed voucher (`buyer_name`, `beneficiary_name` or `message`),
/// and the error to tell on it; null when the request is refused for another reason.
({String field, String error})? giftVoucherTextTooLong(GiftVoucherException e) {
  final match = RegExp(r'^(\w+) is limited to (\d+) characters$').firstMatch(e.message);
  if (e.statusCode != 400 || match == null) return null;
  return (field: match.group(1)!, error: '${match.group(2)} caractères au plus.');
}

/// The message told to the buyer when the API refuses to start a purchase.
String giftVoucherPurchaseErrorMessage(GiftVoucherException e) => switch (e.reason) {
  'too_many_attempts' => 'Trop d\'achats ont été commencés depuis votre connexion. Réessayez dans une heure.',
  _ => giftVoucherErrorMessage(e),
};

/// The message told to the user when the API refuses a request on gift vouchers.
String giftVoucherErrorMessage(GiftVoucherException e) => switch (e.reason) {
  'gift_vouchers_unavailable' => 'L\'achat de bons cadeaux est momentanément indisponible. Revenez un peu plus tard.',
  'invalid_gift_voucher_amount' => 'Le montant doit être un nombre entier d\'euros, de 10\u00a0€ à 300\u00a0€.',
  'gift_voucher_unknown' => 'Aucun bon cadeau ne correspond à ce code. Vérifiez votre saisie.',
  'too_many_attempts' => 'Trop de codes erronés ont été saisis depuis votre connexion. Réessayez dans une heure.',
  'no_collector' => 'Aucun guide encaisseur n\'est désigné : un administrateur doit en désigner un dans les paramètres.',
  'gift_voucher_cancelled' => 'Ce bon est déjà annulé.',
  'payout_line_unavailable' => 'Une des lignes a déjà été reversée ou n\'est plus due. Rechargez les reversements.',
  'payout_not_positive' => 'Le montant d\'un reversement doit être positif : cochez des utilisations dues.',
  'payout_cancelled' => 'Ce reversement est déjà annulé.',
  'collector_without_online_payment' => 'Ce guide n\'a pas le paiement en ligne : il ne peut pas encaisser les bons cadeaux.',
  _ when e.statusCode == null => 'Impossible de joindre le serveur. Réessayez dans un instant.',
  _ => 'Une erreur est survenue. Réessayez dans un instant.',
};
