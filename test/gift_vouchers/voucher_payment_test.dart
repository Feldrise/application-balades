import 'package:balade/features/navigation/public/public.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import '../reservations/booker_app.dart';
import '../support/fake_card_payments.dart';
import 'voucher_payment_api.dart';
import '../support/fields.dart';

/// Within the confirmation period of the balade of 1 December 2026.
final _now = Clock.fixed(DateTime.utc(2026, 11, 29, 10));

/// Opens the payment of the reservation 12 of the booker, on a phone, and runs [check] on it.
Future<void> _onPayment(WidgetTester tester, VoucherPaymentApi api, Future<void> Function() check) async {
  await withFakeApi(api, () async {
    await withClock(_now, () async {
      await pumpManagementApp(tester, api: api, location: '/mes-reservations/12/paiement', user: booker, size: phone);
      await check();
      expectNoOverflow(tester);
    });
  });
}

Future<void> _tap(WidgetTester tester, Finder button) async {
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

/// Types the code in the gift voucher field and checks what the voucher would pay.
Future<void> _check(WidgetTester tester, String code) async {
  final field = fieldNamed('Code du bon cadeau');
  await tester.ensureVisible(field);
  await tester.enterText(field, code);
  await _tap(tester, find.widgetWithText(OutlinedButton, 'Vérifier le code'));
}

void main() {
  testWidgets('a voucher pays part of the reservation, previewed first, and the rest is paid by card', (tester) async {
    final api = VoucherPaymentApi(balances: {'ABCD-EFGH-JKMN-PQRS': 1000});
    await _onPayment(tester, api, () async {
      expect(find.text('Vous avez un bon cadeau ?'), findsOneWidget);
      expect(find.widgetWithText(CallToActionButton, 'Payer 18,50\u00a0€'), findsOneWidget);

      await _check(tester, 'abcd efgh jkmn pqrs');

      expect(find.text('Ce bon paie 10\u00a0€. Il restera 0\u00a0€ sur le bon et 8,50\u00a0€ à payer.'), findsOneWidget);
      expect(api.used, isEmpty, reason: 'nothing is taken before the booker uses the voucher');

      await _tap(tester, find.widgetWithText(OutlinedButton, 'Utiliser ce bon'));

      expect(api.used, ['ABCDEFGHJKMNPQRS']);
      expect(find.text('10\u00a0€ pris sur le bon ABCD-EFGH-JKMN-PQRS. Solde restant sur le bon : 0\u00a0€.'), findsOneWidget);
      expect(find.widgetWithText(CallToActionButton, 'Payer 8,50\u00a0€'), findsOneWidget);
      expect(find.text('Le reste par carte'), findsOneWidget);
      expect(find.text('Vous avez un bon cadeau ?'), findsOneWidget, reason: 'another voucher can pay the rest');
    });
  });

  testWidgets('the rest left by a voucher is paid by card with the new payment', (tester) async {
    final api = VoucherPaymentApi(balances: {'ABCD-EFGH-JKMN-PQRS': 1000});
    final cards = FakeCardPayments();
    await withFakeApi(api, () async {
      await withClock(_now, () async {
        await pumpManagementApp(tester, api: api, location: '/mes-reservations/12/paiement', user: booker, size: phone, cardPayments: cards);
        await _check(tester, 'ABCD-EFGH-JKMN-PQRS');
        await _tap(tester, find.widgetWithText(OutlinedButton, 'Utiliser ce bon'));

        await _tap(tester, find.text('Carte de test complète'));
        final pay = find.widgetWithText(CallToActionButton, 'Payer 8,50\u00a0€');
        await tester.ensureVisible(pay);
        await tester.tap(pay);
        await tester.pumpAndSettle();

        expect(cards.paid, [('pk_test_vera', 'pi_test_42_secret')], reason: 'the payment of 8,50\u00a0€, not the one of 18,50\u00a0€');
        expect(currentLocation(tester), '/mes-reservations/12/payee');
        expect(find.text('Merci, c\'est payé'), findsOneWidget);
        expect(find.text('10\u00a0€ pris sur le bon ABCD-EFGH-JKMN-PQRS. Solde restant sur le bon : 0\u00a0€.'), findsOneWidget);
      });
    });
  });

  testWidgets('vouchers add up, and once they pay it all the reservation is paid without card', (tester) async {
    final api = VoucherPaymentApi(balances: {'AAAA-BBBB-CCCC-DDDD': 1000, 'EEEE-FFFF-GGGG-HHHH': 5000});
    await _onPayment(tester, api, () async {
      await _check(tester, 'AAAA-BBBB-CCCC-DDDD');
      await _tap(tester, find.widgetWithText(OutlinedButton, 'Utiliser ce bon'));
      await _check(tester, 'EEEE-FFFF-GGGG-HHHH');

      expect(find.text('Ce bon paie 8,50\u00a0€. Il restera 41,50\u00a0€ sur le bon et votre réservation sera payée.'), findsOneWidget);
      await _tap(tester, find.widgetWithText(OutlinedButton, 'Utiliser ce bon'));

      expect(api.used, ['AAAABBBBCCCCDDDD', 'EEEEFFFFGGGGHHHH']);
      expect(find.text('10\u00a0€ pris sur le bon AAAA-BBBB-CCCC-DDDD. Solde restant sur le bon : 0\u00a0€.'), findsOneWidget);
      expect(find.text('8,50\u00a0€ pris sur le bon EEEE-FFFF-GGGG-HHHH. Solde restant sur le bon : 41,50\u00a0€.'), findsOneWidget);
      expect(currentLocation(tester), '/mes-reservations/12/payee', reason: 'paid without card');
      expect(find.text('Merci, c\'est payé'), findsOneWidget);
      expect(find.text('Carte de test complète'), findsNothing, reason: 'no card form once paid');
    });
  });

  for (final (reason, status, message) in [
    ('gift_voucher_unknown', 404, 'Aucun bon cadeau ne correspond à ce code. Vérifiez-le et réessayez.'),
    ('gift_voucher_expired', 409, 'Ce bon cadeau est expiré : il ne peut plus être utilisé.'),
    ('gift_voucher_exhausted', 409, 'Ce bon cadeau est épuisé : il ne lui reste rien.'),
    ('gift_voucher_cancelled', 409, 'Ce bon cadeau a été annulé : il ne peut plus être utilisé.'),
    ('online_payment_disabled', 409, 'Cette balade ne se paie pas en ligne : les bons cadeaux ne s\'y appliquent pas.'),
    ('too_many_attempts', 429, 'Trop de codes inconnus ont été essayés. Réessayez dans une heure.'),
  ]) {
    testWidgets('a code refused as $reason is told why', (tester) async {
      final api = VoucherPaymentApi(refusals: {'ABCD-EFGH-JKMN-PQRS': (status, reason)});
      await _onPayment(tester, api, () async {
        await _check(tester, 'ABCD-EFGH-JKMN-PQRS');

        expect(find.text(message), findsOneWidget);
        expect(find.widgetWithText(OutlinedButton, 'Utiliser ce bon'), findsNothing);
        expect(find.widgetWithText(CallToActionButton, 'Payer 18,50\u00a0€'), findsOneWidget, reason: 'the card still pays it all');
      });
    });
  }

  testWidgets('the voucher field is offered only on a confirmed reservation of a balade with online payment', (tester) async {
    for (final api in [
      VoucherPaymentApi(ramble: publicBalade().copyWith(paymentEnabled: false)),
      VoucherPaymentApi(reservation: bookerReservation(status: 'pending')),
    ]) {
      await _onPayment(tester, api, () async {
        expect(find.text('Vous avez un bon cadeau ?'), findsNothing);
      });
    }
  });
}
