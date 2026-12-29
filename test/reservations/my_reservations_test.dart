import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'booker_app.dart';

/// Within the confirmation period of the balade of 1 December 2026: from 28 November until 30 November in the evening.
final _withinPeriod = Clock.fixed(DateTime.utc(2026, 11, 29, 10));

/// After the balade.
final _afterBalade = Clock.fixed(DateTime.utc(2026, 12, 8, 10));

const _sizes = [('on a 390 px phone', phone), ('on desktop', desktop)];

Future<void> _onMyReservations(
  WidgetTester tester, {
  required Size size,
  required List<Map<String, Object?>> bookings,
  Clock? now,
  required Future<void> Function() check,
}) async {
  final api = BookerApi(ramble: publicBalade(), bookings: bookings);
  await withFakeApi(api, () async {
    await withClock(now ?? _withinPeriod, () async {
      await pumpManagementApp(tester, api: api, location: '/mes-reservations', user: booker, size: size);
      await check();
      expectNoOverflow(tester);
    });
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

double _top(WidgetTester tester, String text) => tester.getTopLeft(find.text(text).first).dy;

Finder _call(String label) => find.widgetWithText(CallToActionButton, label);

void main() {
  for (final (name, size) in _sizes) {
    testWidgets('Mes réservations shows first what is to do now, then what is to come, then the past and cancelled ones, $name', (tester) async {
      await _onMyReservations(
        tester,
        size: size,
        bookings: [
          bookerReservation(id: 13, status: 'confirmed', amountPaid: 1850),
          bookerReservation(id: 15, status: 'cancelled'),
          bookerReservation(id: 12),
          bookerReservation(id: 14, status: 'waiting_list'),
          bookerReservation(id: 16, status: 'confirmed'),
        ],
        check: () async {
          expect(find.text('À confirmer maintenant'), findsOneWidget);
          expect(find.text('Confirmée, à payer'), findsOneWidget);
          expect(find.text('Confirmée et payée'), findsOneWidget);
          expect(find.text('Liste d\'attente'), findsOneWidget);
          expect(find.text('Annulée'), findsOneWidget);

          final todo = _top(tester, 'À faire maintenant');
          final upcoming = _top(tester, 'À venir');
          final past = _top(tester, 'Passées et annulées');
          expect([todo, upcoming, past], orderedEquals([todo, upcoming, past]..sort()));
          for (final status in ['À confirmer maintenant', 'Confirmée, à payer']) {
            expect(_top(tester, status), inExclusiveRange(todo, upcoming), reason: '$status is to do now');
          }
          for (final status in ['Confirmée et payée', 'Liste d\'attente']) {
            expect(_top(tester, status), inExclusiveRange(upcoming, past), reason: '$status is to come');
          }
          expect(_top(tester, 'Annulée'), greaterThan(past));
          expect(find.textContaining('Confirmez qui vient avant le 30 novembre'), findsOneWidget);

          expect(find.byType(CallToActionButton), findsOneWidget, reason: 'one yellow button: the first thing to do');
          expect(find.widgetWithText(OutlinedButton, 'Payer 18,50\u00a0€'), findsOneWidget);
          await _tap(tester, _call('Confirmer et payer'));
          expect(currentLocation(tester), '/mes-reservations/12/confirmer');
        },
      );
    });
  }

  testWidgets('a reservation left to pay after the balade stays to do now', (tester) async {
    await _onMyReservations(
      tester,
      size: phone,
      now: _afterBalade,
      bookings: [
        bookerReservation(id: 16, status: 'confirmed'),
        bookerReservation(id: 13, status: 'confirmed', amountPaid: 1850),
      ],
      check: () async {
        expect(find.text('À venir'), findsNothing);
        expect(_top(tester, 'Confirmée, à payer'), lessThan(_top(tester, 'Passées et annulées')));
        expect(_top(tester, 'Confirmée et payée'), greaterThan(_top(tester, 'Passées et annulées')));

        await _tap(tester, _call('Payer 18,50\u00a0€'));
        expect(currentLocation(tester), '/mes-reservations/16/paiement');
      },
    );
  });

  testWidgets('a reservation opens its detail', (tester) async {
    await _onMyReservations(
      tester,
      size: phone,
      bookings: [bookerReservation(id: 13, status: 'confirmed', amountPaid: 1850)],
      check: () async {
        expect(find.textContaining('2 participants, 18,50\u00a0€'), findsOneWidget);
        await _tap(tester, find.text('Sortie champignons'));
        expect(currentLocation(tester), '/mes-reservations/13');
      },
    );
  });

  testWidgets('a booker without reservation is invited to discover the balades', (tester) async {
    await _onMyReservations(
      tester,
      size: phone,
      bookings: [],
      check: () async {
        expect(find.text('Pas encore de réservation'), findsOneWidget);
        await _tap(tester, find.widgetWithText(CallToActionButton, 'Voir les balades'));
        expect(currentLocation(tester), '/balades');
      },
    );
  });

  testWidgets('a visitor is asked to sign in, and comes back to Mes réservations', (tester) async {
    final api = BookerApi(ramble: publicBalade());
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/mes-reservations', size: phone);

      expect(find.text('Connectez-vous pour voir vos réservations'), findsOneWidget);
      await _tap(tester, find.widgetWithText(CallToActionButton, 'Se connecter'));
      expect(currentLocation(tester), '/connexion?redirection=%2Fmes-reservations');
      expectNoOverflow(tester);
    });
  });

  testWidgets('a reservation says it opens, and where it goes: the meeting point and the place', (tester) async {
    final semantics = tester.ensureSemantics();
    final api = BookerApi(
      ramble: publicBalade(meetingPoint: 'Parking de l\'étang, devant le panneau'),
      bookings: [bookerReservation(id: 13, status: 'confirmed', amountPaid: 1850)],
    );
    await withClock(
      Clock.fixed(DateTime(2026, 11, 20, 8)),
      () => withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/mes-reservations', user: booker, size: phone);
        expect(find.textContaining('Parking de l\'étang, devant le panneau, Forêt de Paimpont'), findsOneWidget);
        expect(find.byIcon(LucideIcons.chevronRight), findsOneWidget);
        expect(tester.getSemantics(find.bySemanticsLabel(RegExp('Sortie champignons'))), isSemantics(isLink: true, isFocusable: true, hasTapAction: true));
      }),
    );
    semantics.dispose();
  });
}
