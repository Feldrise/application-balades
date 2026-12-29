import 'dart:async';
import 'dart:convert';

import 'package:balade/features/authentication/authentication_provider.dart';
import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/gift_vouchers/gift_vouchers_service.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/navigation/routes.dart';
import 'package:balade/features/newsletter/newsletter_service.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/reservations/providers/reservation_providers.dart';
import 'package:balade/features/reservations/reservations_service.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:balade/themes/theme.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_card_payments.dart';

/// Screen sizes of the management area tests.
const phone = Size(390, 844);
const tablet = Size(800, 1100);
const desktop = Size(1440, 900);

const vera = Guide(7, firstName: 'Vera', lastName: 'Lemoine', email: 'vera@example.com', isActive: true);
const val = Guide(8, firstName: 'Val', lastName: 'Morin', email: 'val@example.com', isActive: true);

final admin = AuthedUser(
  user: const User(1, email: 'admin@example.com', roles: ['admin'], permissions: ['create:ramble', 'update:ramble', 'delete:ramble', 'view:all-registrations']),
  token: 'admin-token',
);

final guide = AuthedUser(
  user: const User(2, email: 'vera@example.com', roles: ['guide'], permissions: ['create:ramble', 'update:ramble:self', 'view:registrations:self']),
  token: 'guide-token',
);

/// A balade [inDays] days from now (the test's [clock]), at 10h00, in [zone] (`rennes` or `broceliande`, null for a
/// balade saved before zones existed).
Ramble balade(
  int id, {
  required int inDays,
  String title = 'Sortie champignons',
  List<Guide> guides = const [vera],
  int? max = 10,
  int? placesLeft = 10,
  bool published = true,
  bool cancelled = false,
  String location = 'Paimpont',
  String? zone = 'broceliande',
}) {
  final today = clock.now();
  return Ramble(
    id,
    title: title,
    type: 'champignons',
    difficulty: 'facile',
    date: DateTime(today.year, today.month, today.day + inDays, 10),
    location: location,
    zone: zone,
    guides: guides,
    maxParticipants: max,
    placesLeft: placesLeft,
    isCancelled: cancelled,
    publishedAt: published ? DateTime.now().subtract(const Duration(days: 3)) : null,
  );
}

/// A participant of [reservation], as the admin reservations of the API give it.
Map<String, Object?> participant(int id, String firstName, String lastName, {String priceLabel = 'Adulte', double priceAmount = 12, bool priceMissing = false, bool isBooker = false, bool? present}) =>
    {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'price_label': priceMissing ? '' : priceLabel,
      'price_amount': priceMissing ? 0 : priceAmount,
      'price_missing': priceMissing,
      'is_booker': isBooker,
      'present': present,
    };

/// A reservation of the balade [rambleId], as the admin reservations of the API give it.
Map<String, Object?> reservation(
  int id, {
  int rambleId = 1,
  String status = 'confirmed',
  String email = 'claire@example.com',
  String? phone,
  required List<Map<String, Object?>> participants,
  int estimatedAmount = 1200,
  int amountPaid = 0,
  bool hasMissingPrices = false,
  Map<String, Object?>? ramble,
}) => {
  'id': id,
  'created_at': '2026-11-02T10:00:00Z',
  'updated_at': '2026-11-02T10:00:00Z',
  'ramble_id': rambleId,
  'user_id': 40 + id,
  'contact_email': email,
  'contact_phone': phone,
  'status': status,
  'participants': participants,
  'estimated_amount': estimatedAmount,
  'has_missing_prices': hasMissingPrices,
  'amount_paid': amountPaid,
  'amount_due': estimatedAmount - amountPaid,
  'has_successful_payment': amountPaid > 0,
  'payments': [],
  if (ramble != null) 'ramble': ramble,
};

/// The fake API behind the management area: what it serves and the requests it received.
class FakeApi {
  FakeApi({this.rambles = const [], this.guides = const [], List<Map<String, Object?>> reservations = const [], this.myGuide, this.unanswered = const []}) : reservations = [...reservations];

  final List<Ramble> rambles;

  /// The guides of the platform, served by the guides list.
  final List<Guide> guides;

  /// The reservations served by the admin reservations route; a status change updates them.
  final List<Map<String, Object?>> reservations;

  /// The guide profile linked to the signed-in guide, or null when the account is not linked.
  final Guide? myGuide;

  /// Requests whose path matches one of these never get an answer, e.g. to stop on a page while it loads.
  final List<Pattern> unanswered;

  /// When set, the API refuses the roll call with this answer.
  http.Response? presenceRefusal;

  final List<http.Request> requests = [];

  /// The copies made by duplicating a balade; the API serves them as balades too.
  final List<Ramble> duplicates = [];

  /// The emails subscribed to the newsletter.
  final List<String> newsletterSubscriptions = [];

  /// When set, the API refuses the newsletter subscriptions with this answer.
  http.Response? newsletterRefusal;

  Future<http.Response> handle(http.Request request) async {
    requests.add(request);
    final path = request.url.path;
    if (unanswered.any((p) => p.allMatches(path).isNotEmpty)) return Completer<http.Response>().future;
    if (request.method == 'POST' && path.endsWith('/newsletter/subscriptions')) {
      if (newsletterRefusal != null) return newsletterRefusal!;
      newsletterSubscriptions.add((jsonDecode(request.body) as Map<String, Object?>)['email']! as String);
      return http.Response('', 202);
    }
    if (request.method == 'GET' && path.endsWith('/guides/me')) {
      return myGuide == null ? http.Response('{"error":"not found"}', 404) : _json(myGuide!.toJson());
    }
    if (request.method == 'PUT' && path.endsWith('/guides/me')) return _json({});
    if (request.method == 'POST' && path.endsWith('/rambles')) return http.Response('{"id":99}', 201, headers: {'content-type': 'application/json'});
    if (path.endsWith('/guides')) return _json([for (final g in guides) g.toJson()]);
    if (path.endsWith('/rambles')) return _json([for (final r in rambles) if (_matches(r, request.url.queryParameters)) r.toJson()]);
    final duplicated = RegExp(r'/rambles/(\d+)/duplicate$').firstMatch(path)?.group(1);
    if (request.method == 'POST' && duplicated != null) return _duplicate(rambles.firstWhere((r) => '${r.id}' == duplicated), request);
    final cancelled = RegExp(r'/rambles/(\d+)/cancel$').firstMatch(path)?.group(1);
    if (cancelled != null) {
      final ramble = rambles.firstWhere((r) => '${r.id}' == cancelled);
      return _json(ramble.copyWith(isCancelled: true).toJson());
    }
    final statusOf = RegExp(r'/reservations/admin/(\d+)/status$').firstMatch(path)?.group(1);
    if (statusOf != null) {
      final index = reservations.indexWhere((r) => '${r['id']}' == statusOf);
      final status = (jsonDecode(request.body) as Map<String, Object?>)['status'];
      reservations[index] = {...reservations[index], 'status': status};
      return _json(reservations[index]);
    }
    if (request.method == 'PUT' && RegExp(r'/reservations/admin/rambles/\d+/presence$').hasMatch(path)) return presenceRefusal ?? _markPresence(request);
    final rambleId = RegExp(r'/rambles/(\d+)$').firstMatch(path)?.group(1);
    final ramble = [...rambles, ...duplicates].where((r) => '${r.id}' == rambleId).firstOrNull;
    if (ramble != null) return _json(ramble.toJson());
    if (request.method == 'POST' && path.endsWith('/reservations/admin/bulk-action')) {
      final ids = ((jsonDecode(request.body) as Map<String, Object?>)['reservation_ids'] as List).length;
      return _json({'success_count': ids, 'failure_count': 0});
    }
    if (path.endsWith('/reservations/admin')) {
      final query = request.url.queryParametersAll;
      final rambleId = query['ramble_id']?.single;
      final statuses = query['statuses'];
      final search = query['search']?.single.toLowerCase();
      final served = [
        for (final r in reservations)
          if ((rambleId == null || '${r['ramble_id']}' == rambleId) && (statuses == null || statuses.contains(r['status'])) && (search == null || jsonEncode(r).toLowerCase().contains(search))) r,
      ];
      return _json({'reservations': served, 'total': served.length, 'page': 1, 'per_page': 500, 'total_pages': 1});
    }
    return http.Response('{"error":"not faked: $path"}', 404);
  }

  /// Whether the balades list serves [ramble] for the filters of its [query], as the API does for those faked.
  static bool _matches(Ramble ramble, Map<String, String> query) {
    final zone = query['zone'];
    final cancelled = query['is_cancelled'];
    return (zone == null || ramble.zone == zone) && (cancelled == null || '${ramble.isCancelled}' == cancelled);
  }

  /// A draft copy of [source], with the title and date asked, keeping everything else (its zone included), as the API does.
  http.Response _duplicate(Ramble source, http.Request request) {
    final body = jsonDecode(request.body) as Map<String, Object?>;
    final copy = source.copyWith(
      id: 100 + source.id,
      title: body['title'] as String? ?? source.title,
      date: body['date'] == null ? source.date : DateTime.parse(body['date']! as String),
      publishedAt: null,
    );
    duplicates.add(copy);
    return http.Response.bytes(utf8.encode(jsonEncode(copy.toJson())), 201, headers: {'content-type': 'application/json; charset=utf-8'});
  }

  /// Records each presence change on the participant served, as the API does.
  http.Response _markPresence(http.Request request) {
    final changes = (jsonDecode(request.body) as Map<String, Object?>)['changes'] as List;
    final outcomes = <Map<String, Object?>>[];
    for (final change in changes.cast<Map<String, Object?>>()) {
      final id = change['participant_id'];
      for (var i = 0; i < reservations.length; i++) {
        final participants = [for (final p in reservations[i]['participants'] as List) p as Map<String, Object?>];
        final index = participants.indexWhere((p) => p['id'] == id);
        if (index < 0) continue;
        participants[index] = {...participants[index], 'present': change['present']};
        reservations[i] = {...reservations[i], 'participants': participants};
      }
      outcomes.add({'participant_id': id, 'outcome': 'applied', 'present': change['present'], 'presence_marked_at': change['marked_at'], 'presence_marked_by': 2});
    }
    return _json({'participants': outcomes});
  }

  static http.Response _json(Object body) => http.Response.bytes(utf8.encode(jsonEncode(body)), 200, headers: {'content-type': 'application/json; charset=utf-8'});
}

class _SignedIn extends AuthenticationNotifier {
  _SignedIn(AuthedUser user) {
    state = user;
  }
}

/// Runs [body] with every HTTP call of the app answered by [api].
Future<void> withFakeApi(FakeApi api, Future<void> Function() body) => http.runWithClient(body, () => MockClient(api.handle));

/// The location the router is on.
String currentLocation(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Navigator).first)).routerDelegate.currentConfiguration.uri.toString();

/// Pumps the routed app on [location], signed in as [user], on a screen of [size].
/// Must run inside [withFakeApi] with the same [api]: services calling `http` directly reach it through the zone,
/// [ReservationsService] through [reservationsServiceProvider].
Future<void> pumpManagementApp(WidgetTester tester, {required FakeApi api, required String location, required AuthedUser user, required Size size, FakeCardPayments? cardPayments}) async {
  await initializeDateFormatting('fr');
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authenticationProvider.overrideWith((ref) => _SignedIn(user)),
        // ReservationsService.instance keeps the client of the first test that touches it: pages get the fake one through the provider
        reservationsServiceProvider.overrideWithValue(ReservationsService(client: MockClient(api.handle))),
        giftVouchersServiceProvider.overrideWithValue(GiftVouchersService(client: MockClient(api.handle))),
        newsletterServiceProvider.overrideWithValue(NewsletterService(client: MockClient(api.handle))),
        cardPaymentsProvider.overrideWithValue(cardPayments ?? FakeCardPayments()),
      ],
      child: MaterialApp.router(
        theme: appTheme(),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        routerConfig: router(user, initialLocation: location),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
