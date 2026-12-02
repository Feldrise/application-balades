import 'dart:convert';

import 'package:balade/core/constants.dart';
import 'package:balade/features/admin/reservations_management/models/admin_reservation_filter.dart';
import 'package:balade/features/admin/reservations_management/models/admin_reservation_list.dart';
import 'package:balade/features/admin/reservations_management/models/bulk_reservation_action_result.dart';
import 'package:balade/features/reservations/models/reservation/create_reservation_request.dart';
import 'package:balade/features/reservations/models/reservation/reservation.dart';
import 'package:balade/features/reservations/presence.dart';
import 'package:http/http.dart' as http;

/// A reservation refused by the API, with its machine-readable reason when it has one.
class ReservationException implements Exception {
  const ReservationException(this.message, {this.reason, this.statusCode});

  final String message;
  final String? reason;

  /// The HTTP status of the refusal, when the API answered.
  final int? statusCode;

  @override
  String toString() => message;
}

/// The booker already has a reservation for this ramble: [reservationId] is that reservation.
class ReservationAlreadyExistsException extends ReservationException {
  const ReservationAlreadyExistsException(super.message, {required this.reservationId}) : super(reason: 'reservation_already_exists');

  final int reservationId;
}

/// A payment the booker has to make right away, created by the API from the participants' tariffs.
class PaymentToMake {
  const PaymentToMake({required this.amount, required this.clientSecret, required this.publishableKey});

  factory PaymentToMake.fromJson(Map<String, Object?> json) {
    final payment = json['payment'] as Map<String, Object?>;
    return PaymentToMake(amount: (payment['amount'] as num).toInt(), clientSecret: json['client_secret'] as String, publishableKey: json['publishable_key'] as String);
  }

  /// Amount in cents
  final int amount;

  /// Stripe client secret of the payment intent, on the guide's account
  final String clientSecret;

  /// Stripe publishable key of the guide
  final String publishableKey;
}

/// A reservation as saved, with the payment to make right away when there is one.
class ReservationWithPayment {
  const ReservationWithPayment(this.reservation, this.payment, {this.paymentUnavailable = false});

  factory ReservationWithPayment.fromJson(Map<String, Object?> json) {
    final payment = json['payment'];
    return ReservationWithPayment(
      Reservation.fromJson(json),
      payment is Map<String, Object?> ? PaymentToMake.fromJson(payment) : null,
      paymentUnavailable: json['payment_unavailable'] == true,
    );
  }

  final Reservation reservation;
  final PaymentToMake? payment;

  /// The change is saved but the payment could not be prepared: the booker pays later with "Payer".
  final bool paymentUnavailable;
}

/// What a gift voucher pays, or would pay, of a reservation, as the API computes it.
class GiftVoucherUse {
  const GiftVoucherUse({required this.code, required this.amount, required this.voucherBalance, required this.amountDue});

  factory GiftVoucherUse.fromJson(Map<String, Object?> json) =>
      GiftVoucherUse(code: json['code'] as String, amount: (json['amount'] as num).toInt(), voucherBalance: (json['voucher_balance'] as num).toInt(), amountDue: (json['amount_due'] as num).toInt());

  /// The code of the voucher, in groups separated by dashes
  final String code;

  /// Amount in cents taken from the voucher: the least of its balance and the amount due
  final int amount;

  /// Balance in cents left on the voucher after the use
  final int voucherBalance;

  /// Amount in cents the reservation still owes after the use, to pay by card
  final int amountDue;
}

/// The reservation once a gift voucher paid part of it, with the payment by card of the rest, null when it is paid.
class ReservationPaidByGiftVoucher extends ReservationWithPayment {
  const ReservationPaidByGiftVoucher(super.reservation, super.payment, {required this.use, super.paymentUnavailable});

  factory ReservationPaidByGiftVoucher.fromJson(Map<String, Object?> json) {
    final withPayment = ReservationWithPayment.fromJson(json);
    return ReservationPaidByGiftVoucher(
      withPayment.reservation,
      withPayment.payment,
      use: GiftVoucherUse.fromJson(json['gift_voucher_use']! as Map<String, Object?>),
      paymentUnavailable: withPayment.paymentUnavailable,
    );
  }

  final GiftVoucherUse use;
}

/// Told to the booker when a change is saved but its payment could not be prepared.
const kPaymentUnavailableMessage = 'Le paiement n\'a pas pu être préparé pour le moment. Vous pourrez régler plus tard avec « Payer » sur votre réservation.';

class ReservationsService {
  ReservationsService({http.Client? client, String? baseUrl}) : _client = client ?? http.Client(), _serviceUrl = '${baseUrl ?? kApiBaseUrl}/reservations';

  static final ReservationsService instance = ReservationsService();

  final http.Client _client;
  final String _serviceUrl;

  /// Create a reservation. Public: the booker's account is found or created from the contact email.
  Future<Reservation> createReservation(CreateReservationRequest request) async {
    final response = await _client.post(Uri.parse(_serviceUrl), headers: _headers(null), body: jsonEncode(request.toJson()));

    if (response.statusCode == 201) {
      return Reservation.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  /// Get one reservation, for its booker or an allowed admin or guide
  Future<Reservation> fetchReservation(int id, {required String token}) async {
    final response = await _client.get(Uri.parse('$_serviceUrl/$id'), headers: _headers(token));

    if (response.statusCode == 200) {
      return Reservation.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  /// Get the reservations of the authenticated booker
  Future<List<Reservation>> fetchUserReservations({required String token}) async {
    final response = await _client.get(Uri.parse(_serviceUrl), headers: _headers(token));

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list.map((json) => Reservation.fromJson(json as Map<String, Object?>)).toList();
    }
    throw _exceptionFrom(response);
  }

  /// Add participants to a reservation, all of them or none. Participants added to a confirmed
  /// reservation are confirmed with it, and their complementary payment comes with the reservation.
  Future<ReservationWithPayment> addParticipants(int id, List<ParticipantRequest> participants, {required String token}) async {
    final response = await _client.post(Uri.parse('$_serviceUrl/$id/participants'), headers: _headers(token), body: jsonEncode({'participants': participants.map((p) => p.toJson()).toList()}));
    return _reservationWithPaymentFrom(response);
  }

  /// Confirm the reservation, for its booker only. When online payment is enabled, the payment of the
  /// amount due comes with the reservation; confirming again a confirmed reservation gives what is still due.
  Future<ReservationWithPayment> confirmReservation(int id, {required String token}) async {
    final response = await _client.put(Uri.parse('$_serviceUrl/$id/confirm'), headers: _headers(token));
    return _reservationWithPaymentFrom(response);
  }

  /// What the gift voucher of [code] (whatever its case, spaces and dashes) would pay of the confirmed reservation,
  /// without taking anything from it. Refused as [useGiftVoucher] is.
  Future<GiftVoucherUse> previewGiftVoucher(int id, String code, {required String token}) async {
    final response = await _client.post(Uri.parse('$_serviceUrl/$id/gift-vouchers/preview'), headers: _headers(token), body: jsonEncode({'code': code}));

    if (response.statusCode == 200) {
      return GiftVoucherUse.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  /// Pay the confirmed reservation with the gift voucher of [code]: the use is final. The API refuses the code with
  /// `gift_voucher_unknown`, `gift_voucher_expired`, `gift_voucher_exhausted`, `gift_voucher_cancelled`,
  /// `online_payment_disabled`, `nothing_to_pay`, `payment_being_collected` or `too_many_attempts`.
  Future<ReservationPaidByGiftVoucher> useGiftVoucher(int id, String code, {required String token}) async {
    final response = await _client.post(Uri.parse('$_serviceUrl/$id/gift-vouchers'), headers: _headers(token), body: jsonEncode({'code': code}));

    if (response.statusCode == 200) {
      return ReservationPaidByGiftVoucher.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  /// Give back [amount] cents of the use [useId] of a gift voucher on the reservation to the voucher, for the guide of the
  /// ramble or an admin managing the payments. The API refuses with `recredit_exceeds_net_amount`, `gift_voucher_expired`
  /// or `gift_voucher_cancelled`.
  Future<Reservation> recreditGiftVoucherUse(int id, int useId, int amount, {required String token}) async {
    final response = await _client.post(Uri.parse('$_serviceUrl/$id/gift-voucher-uses/$useId/recredit'), headers: _headers(token), body: jsonEncode({'amount': amount}));
    return _reservationFrom(response);
  }

  /// Change the name and tariff of a participant, as long as the reservation is not paid
  Future<Reservation> updateParticipant(int id, int participantId, {required String firstName, required String lastName, required String priceLabel, required String token}) async {
    final response = await _client.put(
      Uri.parse('$_serviceUrl/$id/participants/$participantId'),
      headers: _headers(token),
      body: jsonEncode({'first_name': firstName, 'last_name': lastName, 'price_label': priceLabel}),
    );
    return _reservationFrom(response);
  }

  /// Remove a participant; removing the last one cancels the reservation
  Future<Reservation> removeParticipant(int id, int participantId, {required String token}) async {
    final response = await _client.delete(Uri.parse('$_serviceUrl/$id/participants/$participantId'), headers: _headers(token));
    return _reservationFrom(response);
  }

  /// Cancel the whole reservation
  Future<Reservation> cancelReservation(int id, {required String token}) async {
    final response = await _client.put(Uri.parse('$_serviceUrl/$id/cancel'), headers: _headers(token));
    return _reservationFrom(response);
  }

  // ===============================
  // ADMIN METHODS
  // ===============================

  /// List the reservations with their participants, for admins and guides: the API filters, sorts and
  /// paginates, and limits a guide to the rambles they guide.
  Future<AdminReservationList> fetchAdminReservations({
    required String token,
    AdminReservationFilter filter = const AdminReservationFilter(),
    int page = 1,
    int perPage = 50,
    String sortBy = 'created_at',
    bool sortAscending = false,
  }) async {
    String day(DateTime date) => date.toIso8601String().split('T')[0];

    final query = <String, Object>{
      if (filter.rambleId != null) 'ramble_id': '${filter.rambleId}',
      if (filter.userId != null) 'user_id': '${filter.userId}',
      if (filter.email?.isNotEmpty ?? false) 'email': filter.email!,
      if (filter.statuses?.isNotEmpty ?? false) 'statuses': filter.statuses!,
      if (filter.dateFrom != null) 'date_from': day(filter.dateFrom!),
      if (filter.dateTo != null) 'date_to': day(filter.dateTo!),
      if (filter.search?.isNotEmpty ?? false) 'search': filter.search!,
      if (filter.rambleTitle?.isNotEmpty ?? false) 'ramble_title': filter.rambleTitle!,
      'page': '$page',
      'per_page': '$perPage',
      'sort_by': sortBy,
      'sort_order': sortAscending ? 'asc' : 'desc',
    };

    final response = await _client.get(Uri.parse('$_serviceUrl/admin').replace(queryParameters: query), headers: _headers(token));

    if (response.statusCode == 200) {
      return AdminReservationList.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  /// Set the status of a reservation, as a whole. The API refuses with `not_enough_places` a reservation
  /// brought back to pending or confirmed that does not fit in the places left, and gives the places released
  /// to the waiting list. [sendEmail] tells the booker.
  Future<Reservation> updateReservationStatus(int id, {required String status, String? reason, bool sendEmail = false, required String token}) async {
    final response = await _client.put(
      Uri.parse('$_serviceUrl/admin/$id/status'),
      headers: _headers(token),
      body: jsonEncode({'status': status, if (reason != null) 'reason': reason, 'send_email': sendEmail}),
    );
    return _reservationFrom(response);
  }

  /// Delete a reservation; the places it held go to the waiting list
  Future<void> deleteReservation(int id, {required String token}) async {
    final response = await _client.delete(Uri.parse('$_serviceUrl/admin/$id'), headers: _headers(token));

    if (response.statusCode != 204) {
      throw _exceptionFrom(response);
    }
  }

  /// Apply an action (`confirm`, `cancel`, `move_to_waiting` or `delete`) to several reservations. Each one
  /// follows the rules of the single action and fails separately: see [BulkReservationActionResult.errors].
  Future<BulkReservationActionResult> performBulkAction(List<int> reservationIds, {required String action, String? reason, bool sendEmail = false, required String token}) async {
    final response = await _client.post(
      Uri.parse('$_serviceUrl/admin/bulk-action'),
      headers: _headers(token),
      body: jsonEncode({'reservation_ids': reservationIds, 'action': action, if (reason != null) 'reason': reason, 'send_email': sendEmail}),
    );

    if (response.statusCode == 200) {
      return BulkReservationActionResult.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  /// Correct the name or the tariff of a participant, the omitted fields being kept. Once the reservation
  /// is paid, the tariff is frozen (`reservation_paid`) but the name can still be corrected.
  Future<Reservation> updateParticipantAsAdmin(int id, int participantId, {String? firstName, String? lastName, String? priceLabel, required String token}) async {
    final response = await _client.put(
      Uri.parse('$_serviceUrl/admin/$id/participants/$participantId'),
      headers: _headers(token),
      body: jsonEncode({if (firstName != null) 'first_name': firstName, if (lastName != null) 'last_name': lastName, if (priceLabel != null) 'price_label': priceLabel}),
    );
    return _reservationFrom(response);
  }

  /// Record the presence changes of the participants of a balade, from its day on. The latest change wins:
  /// changes made offline can be sent again safely. Each change gets its own outcome.
  Future<List<PresenceOutcome>> markPresence(int rambleId, List<PresenceChange> changes, {required String token}) async {
    final response = await _client.put(
      Uri.parse('$_serviceUrl/admin/rambles/$rambleId/presence'),
      headers: _headers(token),
      body: jsonEncode({'changes': [for (final change in changes) change.toJson()]}),
    );

    if (response.statusCode == 200) {
      final participants = (jsonDecode(response.body) as Map<String, Object?>)['participants'] as List;
      return [for (final json in participants) PresenceOutcome.fromJson(json as Map<String, Object?>)];
    }
    throw _exceptionFrom(response);
  }

  Reservation _reservationFrom(http.Response response) {
    if (response.statusCode == 200) {
      return Reservation.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  ReservationWithPayment _reservationWithPaymentFrom(http.Response response) {
    if (response.statusCode == 200) {
      return ReservationWithPayment.fromJson(jsonDecode(response.body) as Map<String, Object?>);
    }
    throw _exceptionFrom(response);
  }

  ReservationException _exceptionFrom(http.Response response) {
    Map<String, Object?> body = const {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, Object?>) body = decoded;
    } catch (_) {
      // Not a JSON error body: fall back to the status code below.
    }

    final message = (body['error'] as String?) ?? 'Reservation failed (${response.statusCode})';
    final reason = body['reason'] as String?;
    final reservationId = body['reservation_id'];
    if (reason == 'reservation_already_exists' && reservationId is int) {
      return ReservationAlreadyExistsException(message, reservationId: reservationId);
    }
    return ReservationException(message, reason: reason, statusCode: response.statusCode);
  }

  Map<String, String> _headers(String? token) => {'Content-Type': 'application/json', if (token != null) 'Authorization': 'Bearer $token'};
}
