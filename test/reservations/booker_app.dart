import 'dart:convert';

import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:clock/clock.dart';
import 'package:http/http.dart' as http;

import '../management/management_app.dart';

/// The booker signed in during the booker tests.
final booker = AuthedUser(
  user: const User(40, email: 'claire@example.com', roles: ['user'], permissions: []),
  token: 'booker-token',
);

/// The guide of the balade, with the phone they gave.
const guideWithPhone = Guide(7, firstName: 'Vera', lastName: 'Lemoine', email: 'vera@example.com', phone: '+33612345678', isActive: true);

/// The balade of the reservations, as the public API gives it.
Ramble publicBalade({
  int id = 3,
  List<Guide> guides = const [guideWithPhone],
  String? meetingPoint = 'Parking de l\'étang, Paimpont',
  double? latitude = 48.0156,
  double? longitude = -2.1696,
  String? equipment = 'Chaussures de marche et une gourde',
  String? prerequisites = 'Savoir marcher deux heures',
  DateTime? date,
}) => Ramble(
  id,
  title: 'Sortie champignons',
  type: 'champignons',
  difficulty: 'facile',
  date: date ?? DateTime.utc(2026, 12, 1, 9),
  location: 'Forêt de Paimpont',
  meetingPoint: meetingPoint,
  meetingLatitude: latitude,
  meetingLongitude: longitude,
  equipmentNeeded: equipment,
  prerequisites: prerequisites,
  guides: guides,
  paymentEnabled: true,
  publishedAt: DateTime.utc(2026, 10, 1),
);

/// A reservation of the booker for the balade 3, as the API gives it.
Map<String, Object?> bookerReservation({
  int id = 12,
  String status = 'pending',
  String? confirmationDeadline,
  int estimatedAmount = 1850,
  int amountPaid = 0,
  List<Map<String, Object?>>? participants,
}) => {
  'id': id,
  'created_at': '2026-11-02T10:00:00Z',
  'updated_at': '2026-11-02T10:00:00Z',
  'ramble_id': 3,
  'user_id': 40,
  'contact_email': 'claire@example.com',
  'status': status,
  'confirmation_deadline': confirmationDeadline,
  'participants':
      participants ??
      [
        {'id': 1, 'first_name': 'Claire', 'last_name': 'Martin', 'price_label': 'Adulte', 'price_amount': 12.5, 'is_booker': true},
        {'id': 2, 'first_name': 'Léo', 'last_name': 'Martin', 'price_label': 'Enfant', 'price_amount': 6.0, 'is_booker': false},
      ],
  'estimated_amount': estimatedAmount,
  'has_missing_prices': false,
  'has_successful_payment': amountPaid > 0,
  'payments': amountPaid > 0
      ? [
          {'id': 5, 'created_at': '2026-11-02T10:00:00Z', 'amount': amountPaid, 'currency': 'eur', 'status': 'succeeded', 'paid_at': '2026-11-03T10:00:00Z'},
        ]
      : [],
  'amount_paid': amountPaid,
  'amount_due': estimatedAmount - amountPaid,
  'ramble': {'title': 'Sortie champignons', 'date': '2026-12-01T09:00:00Z', 'location': 'Forêt de Paimpont'},
};

/// The fake API of a booker: their reservations, and the balade they are for. Like the API, it creates a reservation
/// in the waiting list when its participants do not fit in the places left, confirmed right away within 3 days of
/// the balade, pending otherwise; it refuses a second reservation of the same email for the balade.
class BookerApi extends FakeApi {
  BookerApi({required Ramble ramble, List<Map<String, Object?>> bookings = const []}) : bookings = [...bookings], super(rambles: [ramble]);

  final List<Map<String, Object?>> bookings;

  /// The bodies of the reservations created, of the participants added and the confirmations, in order.
  final List<Map<String, Object?>> created = [];
  final List<Map<String, Object?>> added = [];
  final List<int> confirmed = [];

  Ramble get _ramble => rambles.first;

  @override
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    if (request.method == 'GET' && path.endsWith('/reservations')) return _ok(bookings);
    if (request.method == 'POST' && path.endsWith('/reservations')) return _create(request);
    final id = RegExp(r'/reservations/(\d+)$').firstMatch(path)?.group(1);
    if (request.method == 'GET' && id != null) {
      final found = bookings.where((r) => '${r['id']}' == id).firstOrNull;
      return found == null ? http.Response('{"error":"not found"}', 404) : _ok(found);
    }
    final participantRemoved = RegExp(r'/reservations/(\d+)/participants/(\d+)$').firstMatch(path);
    if (request.method == 'DELETE' && participantRemoved != null) {
      requests.add(request);
      final index = _indexOf(participantRemoved.group(1)!);
      final participants = [
        for (final p in bookings[index]['participants'] as List)
          if ('${(p as Map)['id']}' != participantRemoved.group(2)) p as Map<String, Object?>,
      ];
      bookings[index] = _withParticipants(bookings[index], participants);
      if (participants.isEmpty) bookings[index] = {...bookings[index], 'status': 'cancelled'};
      return _ok(bookings[index]);
    }
    final participantUpdated = RegExp(r'/reservations/(\d+)/participants/(\d+)$').firstMatch(path);
    if (request.method == 'PUT' && participantUpdated != null) {
      requests.add(request);
      final body = jsonDecode(request.body) as Map<String, Object?>;
      final index = _indexOf(participantUpdated.group(1)!);
      final participants = [
        for (final p in (bookings[index]['participants'] as List).cast<Map<String, Object?>>())
          '${p['id']}' == participantUpdated.group(2) ? {...p, 'first_name': body['first_name'], 'last_name': body['last_name'], 'price_label': body['price_label']} : p,
      ];
      bookings[index] = _withParticipants(bookings[index], participants);
      return _ok(bookings[index]);
    }
    final participantsAdded = RegExp(r'/reservations/(\d+)/participants$').firstMatch(path)?.group(1);
    if (request.method == 'POST' && participantsAdded != null) {
      requests.add(request);
      final body = jsonDecode(request.body) as Map<String, Object?>;
      added.add(body);
      final index = _indexOf(participantsAdded);
      final before = (bookings[index]['participants'] as List).cast<Map<String, Object?>>();
      final more = _participantsOf(body, firstId: before.length + 1);
      bookings[index] = _withParticipants(bookings[index], [...before, ...more]);
      final paysNow = bookings[index]['status'] == 'confirmed' && _ramble.paymentEnabled;
      final amount = more.fold(0, (sum, p) => sum + ((p['price_amount']! as num) * 100).round());
      return _ok({...bookings[index], 'payment': paysNow && amount > 0 ? paymentOf(amount) : null, 'payment_unavailable': false});
    }
    final confirm = RegExp(r'/reservations/(\d+)/confirm$').firstMatch(path)?.group(1);
    if (request.method == 'PUT' && confirm != null) {
      requests.add(request);
      confirmed.add(int.parse(confirm));
      final index = _indexOf(confirm);
      bookings[index] = {...bookings[index], 'status': 'confirmed'};
      final due = bookings[index]['amount_due']! as int;
      return _ok({...bookings[index], 'payment': _ramble.paymentEnabled && due > 0 ? paymentOf(due) : null, 'payment_unavailable': false});
    }
    final cancelled = RegExp(r'/reservations/(\d+)/cancel$').firstMatch(path)?.group(1);
    if (request.method == 'PUT' && cancelled != null) {
      requests.add(request);
      final index = _indexOf(cancelled);
      bookings[index] = {...bookings[index], 'status': 'cancelled'};
      return _ok(bookings[index]);
    }
    return super.handle(request);
  }

  int _indexOf(String id) => bookings.indexWhere((r) => '${r['id']}' == id);

  http.Response _create(http.Request request) {
    final body = jsonDecode(request.body) as Map<String, Object?>;
    created.add(body);
    final email = body['contact_email'];
    final existing = bookings.where((r) => r['ramble_id'] == body['ramble_id'] && r['status'] != 'cancelled' && r['contact_email'] == email).firstOrNull;
    if (existing != null) {
      return http.Response(
        jsonEncode({'error': 'a reservation already exists', 'reason': 'reservation_already_exists', 'reservation_id': existing['id']}),
        409,
      );
    }
    final participants = _participantsOf(body);
    final placesLeft = _ramble.placesLeft;
    final untilRamble = _ramble.date!.difference(clock.now());
    final status = placesLeft != null && participants.length > placesLeft
        ? 'waiting_list'
        : (!untilRamble.isNegative && untilRamble <= const Duration(days: 3) ? 'confirmed' : 'pending');
    final reservation = _withParticipants({
      'id': 50 + created.length,
      'created_at': '2026-11-02T10:00:00Z',
      'updated_at': '2026-11-02T10:00:00Z',
      'ramble_id': _ramble.id,
      'user_id': 40,
      'contact_email': email,
      'status': status,
      'amount_paid': 0,
      'payments': [],
      'ramble': {'title': _ramble.title, 'date': _ramble.date!.toUtc().toIso8601String(), 'location': _ramble.location},
    }, participants);
    bookings.add(reservation);
    return http.Response.bytes(utf8.encode(jsonEncode(reservation)), 201, headers: {'content-type': 'application/json; charset=utf-8'});
  }

  /// The participants of [body], with the amount of their tariff on the balade.
  List<Map<String, Object?>> _participantsOf(Map<String, Object?> body, {int firstId = 1}) => [
    for (final (i, p) in (body['participants']! as List).cast<Map<String, Object?>>().indexed)
      {
        'id': firstId + i,
        'first_name': p['first_name'],
        'last_name': p['last_name'],
        'price_label': p['price_label'],
        'price_amount': _ramble.prices.where((price) => price.label == p['price_label']).firstOrNull?.amount ?? 0,
        'is_booker': p['is_booker'],
      },
  ];

  /// [reservation] with [participants], its estimated amount and amount due computed from their tariffs.
  static Map<String, Object?> _withParticipants(Map<String, Object?> reservation, List<Map<String, Object?>> participants) {
    final estimated = participants.fold(0, (sum, p) => sum + ((p['price_amount']! as num) * 100).round());
    return {...reservation, 'participants': participants, 'estimated_amount': estimated, 'amount_due': estimated - ((reservation['amount_paid'] as int?) ?? 0)};
  }

  int _payments = 0;

  /// A payment by card of [amount] cents on the guide's account.
  Map<String, Object?> paymentOf(int amount) {
    _payments++;
    return {
      'payment': {'id': 40 + _payments, 'amount': amount, 'status': 'pending', 'guide_id': 7},
      'client_secret': 'pi_test_${40 + _payments}_secret',
      'publishable_key': 'pk_test_vera',
    };
  }

  static http.Response _ok(Object body) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json; charset=utf-8'});
}
