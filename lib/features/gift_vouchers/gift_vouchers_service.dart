import 'dart:convert';

import 'package:balade/core/constants.dart';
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

  /// Prepares the card payment of a voucher of [amount] cents on the Stripe of the collector.
  Future<PaymentToMake> purchase({required String buyerName, required String buyerEmail, required int amount, String? beneficiaryName, String? message}) async {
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

/// The message told to the user when the API refuses a request on gift vouchers.
String giftVoucherErrorMessage(GiftVoucherException e) => switch (e.reason) {
  'gift_vouchers_unavailable' => 'L\'achat de bons cadeaux est momentanément indisponible. Revenez un peu plus tard.',
  'invalid_gift_voucher_amount' => 'Le montant doit être un nombre entier d\'euros, de 10 € à 300 €.',
  'gift_voucher_unknown' => 'Aucun bon cadeau ne correspond à ce code. Vérifiez votre saisie.',
  'too_many_attempts' => 'Trop de codes erronés ont été saisis depuis votre connexion. Réessayez dans une heure.',
  'collector_without_online_payment' => 'Ce guide n\'a pas le paiement en ligne : il ne peut pas encaisser les bons cadeaux.',
  _ when e.statusCode == null => 'Impossible de joindre le serveur. Réessayez dans un instant.',
  _ => 'Une erreur est survenue. Réessayez dans un instant.',
};
