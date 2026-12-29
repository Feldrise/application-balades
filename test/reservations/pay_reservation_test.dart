import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/payments/card_payments.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import '../support/fake_card_payments.dart';
import 'booker_app.dart';

/// Within the confirmation period of the balade of 1 December 2026.
final _now = Clock.fixed(DateTime.utc(2026, 11, 29, 10));

const _sizes = [('on a 390 px phone', phone), ('on desktop', desktop)];

/// Opens the payment of the confirmed reservation 12 of the booker, as from its detail (no payment in hand).
Future<void> _onPayment(WidgetTester tester, {Size size = phone, FakeCardPayments? cards, required Future<void> Function() check}) async {
  final api = BookerApi(
    ramble: publicBalade(),
    bookings: [bookerReservation(status: 'confirmed')],
  );
  await withFakeApi(api, () async {
    await withClock(_now, () async {
      await pumpManagementApp(tester, api: api, location: '/mes-reservations/12/paiement', user: booker, size: size, cardPayments: cards);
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

void main() {
  for (final (name, size) in _sizes) {
    testWidgets('the booker sees the recap, the gift voucher before the card, pays and is thanked with the meeting point, $name', (tester) async {
      final cards = FakeCardPayments();
      await _onPayment(
        tester,
        size: size,
        cards: cards,
        check: () async {
          expect(find.text('Plus qu\'à payer'), findsOneWidget);
          expect(find.text('Léo Martin, enfant'), findsOneWidget);
          expect(find.text('Vous avez un bon cadeau ?'), findsOneWidget);
          expect(find.text('Carte bancaire'), findsOneWidget);
          expect(find.textContaining('même après la balade'), findsOneWidget);

          final recap = tester.getTopLeft(find.text('Léo Martin, enfant'));
          final voucher = tester.getTopLeft(find.text('Vous avez un bon cadeau ?'));
          final card = tester.getTopLeft(find.text('Carte bancaire'));
          expect(voucher.dy, lessThan(card.dy), reason: 'the gift voucher comes before the card');
          if (size == phone) {
            expect(recap.dy, lessThan(voucher.dy), reason: 'the recap comes first on a phone');
          } else {
            expect(recap.dx, greaterThan(voucher.dx), reason: 'the recap is on the right on desktop');
          }

          await _tap(tester, find.text('Carte de test complète'));
          await _tap(tester, _call('Payer 18,50\u00a0€'));

          expect(cards.paid, hasLength(1));
          expect(currentLocation(tester), '/mes-reservations/12/payee');
          expect(find.text('Merci, c\'est payé'), findsOneWidget);
          expect(find.textContaining('Parking de l\'étang, Paimpont'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsOneWidget);

          await _tap(tester, find.text('Offrir une balade à quelqu\'un'));
          expect(currentLocation(tester), '/bon-cadeau');
        },
      );
    });
  }

  testWidgets('the thank-you page leads back to the reservation', (tester) async {
    await _onPayment(
      tester,
      cards: FakeCardPayments(),
      check: () async {
        await _tap(tester, find.text('Carte de test complète'));
        await _tap(tester, _call('Payer 18,50\u00a0€'));
        await _tap(tester, find.widgetWithText(OutlinedButton, 'Voir ma réservation'));
        expect(currentLocation(tester), '/mes-reservations/12');
      },
    );
  });

  testWidgets('a card payment that does not go through stays on the payment, to try again', (tester) async {
    final cards = FakeCardPayments()..outcome = CardPaymentOutcome.notCompleted;
    await _onPayment(
      tester,
      cards: cards,
      check: () async {
        await _tap(tester, find.text('Carte de test complète'));
        await _tap(tester, _call('Payer 18,50\u00a0€'));

        expect(currentLocation(tester), '/mes-reservations/12/paiement');
        expect(find.textContaining('Le paiement n\'a pas abouti'), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
      },
    );
  });

  for (final (name, size) in _sizes) {
    testWidgets('the booker may pay later, from the reservation, told so in a whole sentence, $name', (tester) async {
      await _onPayment(
        tester,
        size: size,
        check: () async {
          expect(find.textContaining('depuis votre réservation, même après la balade.'), findsOneWidget);
          expect(find.text('Vous pourrez payer depuis votre réservation, même après la balade.'), findsOneWidget);
          await _tap(tester, find.text('Payer plus tard'));
          expect(currentLocation(tester), '/mes-reservations/12');
        },
      );
    });
  }

  testWidgets('a visitor is asked to sign in, and comes back to the payment', (tester) async {
    final api = BookerApi(
      ramble: publicBalade(),
      bookings: [bookerReservation(status: 'confirmed')],
    );
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/mes-reservations/12/paiement', size: phone);

      await _tap(tester, find.widgetWithText(CallToActionButton, 'Se connecter'));
      expect(currentLocation(tester), '/connexion?redirection=%2Fmes-reservations%2F12%2Fpaiement');
    });
  });
}
