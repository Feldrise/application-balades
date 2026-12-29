import 'package:balade/features/navigation/public/public.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'booker_app.dart';

/// Within the confirmation period of the balade of 1 December 2026.
final _withinPeriod = Clock.fixed(DateTime.utc(2026, 11, 29, 10));

/// Before the confirmation period, which opens on 28 November.
final _beforePeriod = Clock.fixed(DateTime.utc(2026, 11, 20, 10));

const _sizes = [('on a 390 px phone', phone), ('on desktop', desktop)];

/// Opens the confirmation of the reservation 12 of the booker, from the link of the email.
Future<void> _onConfirm(WidgetTester tester, {required BookerApi api, Clock? now, Size size = phone, required Future<void> Function() check}) async {
  await withFakeApi(api, () async {
    await withClock(now ?? _withinPeriod, () async {
      await pumpManagementApp(tester, api: api, location: '/mes-reservations/12/confirmer', user: booker, size: size);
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

Finder _call(String label) => find.widgetWithText(CallToActionButton, label);

Finder _comes(String name) => find.widgetWithText(CheckboxListTile, name);

void main() {
  for (final (name, size) in _sizes) {
    testWidgets('the booker unticks who no longer comes, sees the total again, confirms the others and goes to the payment, $name', (tester) async {
      final api = BookerApi(ramble: publicBalade(), bookings: [bookerReservation()]);
      await _onConfirm(
        tester,
        api: api,
        size: size,
        check: () async {
          expect(find.textContaining('Qui vient le 1er décembre\u00a0?'), findsOneWidget);
          expect(find.textContaining('Sans confirmation avant le 30 novembre'), findsOneWidget);
          expect(_call('Confirmer et payer 18,50\u00a0€'), findsOneWidget);

          await _tap(tester, _comes('Léo Martin'));
          expect(find.text('ne vient plus'), findsOneWidget);
          expect(_call('Confirmer et payer 12,50\u00a0€'), findsOneWidget);

          await _tap(tester, _call('Confirmer et payer 12,50\u00a0€'));
          final calls = [for (final r in api.requests.where((r) => r.method != 'GET')) '${r.method} ${r.url.path.split('/api/v1').last}'];
          expect(calls, ['DELETE /reservations/12/participants/2', 'PUT /reservations/12/confirm']);
          expect(currentLocation(tester), '/mes-reservations/12/paiement');
        },
      );
    });
  }

  testWidgets('the last participant cannot be unticked: cancelling is done from the reservation', (tester) async {
    await _onConfirm(
      tester,
      api: BookerApi(ramble: publicBalade(), bookings: [bookerReservation()]),
      check: () async {
        await _tap(tester, _comes('Léo Martin'));
        await _tap(tester, _comes('Claire Martin (vous)'));

        expect(find.text('ne vient plus'), findsOneWidget);
        expect(_call('Confirmer et payer 12,50\u00a0€'), findsOneWidget);
      },
    );
  });

  testWidgets('a balade without online payment is confirmed only, back to the reservation', (tester) async {
    final api = BookerApi(ramble: publicBalade().copyWith(paymentEnabled: false), bookings: [bookerReservation()]);
    await _onConfirm(
      tester,
      api: api,
      check: () async {
        await _tap(tester, _call('Confirmer'));

        expect(api.confirmed, [12]);
        expect(currentLocation(tester), '/mes-reservations/12');
        expect(find.text('Confirmée'), findsNWidgets(2), reason: 'the status, and the step done');
      },
    );
  });

  for (final (situation, status, now) in [
    ('already confirmed', 'confirmed', _withinPeriod),
    ('not yet to confirm', 'pending', _beforePeriod),
    ('cancelled', 'cancelled', _withinPeriod),
  ]) {
    testWidgets('a reservation $situation leads back to its detail', (tester) async {
      final api = BookerApi(
        ramble: publicBalade(),
        bookings: [bookerReservation(status: status)],
      );
      await _onConfirm(
        tester,
        api: api,
        now: now,
        check: () async {
          expect(currentLocation(tester), '/mes-reservations/12');
          expect(api.confirmed, isEmpty);
        },
      );
    });
  }

  testWidgets('a visitor coming from the email is asked to sign in, and comes back to the confirmation', (tester) async {
    final api = BookerApi(ramble: publicBalade(), bookings: [bookerReservation()]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/mes-reservations/12/confirmer', size: phone);

      await _tap(tester, find.widgetWithText(CallToActionButton, 'Se connecter'));
      expect(currentLocation(tester), '/connexion?redirection=%2Fmes-reservations%2F12%2Fconfirmer');
    });
  });
}
