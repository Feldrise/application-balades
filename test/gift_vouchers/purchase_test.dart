import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:balade/features/payments/card_payments.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import '../support/fake_card_payments.dart';
import 'gift_voucher_api.dart';

Future<void> _fillBuyer(WidgetTester tester) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Votre nom *'), 'Alice Martin');
  await tester.enterText(find.widgetWithText(TextFormField, 'Votre email *'), 'alice@example.com');
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  final button = find.widgetWithText(FilledButton, label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _completeCard(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Carte de test complète'));
  await tester.tap(find.text('Carte de test complète'));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('a catalogue with nothing to show leads to the gift vouchers $name', (tester) async {
      final api = GiftVoucherApi();
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/balades', size: size);

        await tester.ensureVisible(find.text('Offrir une balade en bon cadeau'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Offrir une balade en bon cadeau'));
        await tester.pumpAndSettle();

        expect(currentLocation(tester), '/bon-cadeau');
        expect(find.text('Offrir un bon cadeau'), findsWidgets);
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('a visitor buys a voucher of a suggested amount, for someone, and pays it by card', (tester) async {
    final api = GiftVoucherApi();
    final cards = FakeCardPayments();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone, cardPayments: cards);

      for (final suggested in ['20 €', '30 €', '50 €', '100 €']) {
        expect(find.widgetWithText(ChoiceChip, suggested), findsOneWidget, reason: suggested);
      }
      await _fillBuyer(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, '50 €'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Nom du bénéficiaire'), 'Bob');
      await tester.enterText(find.widgetWithText(TextFormField, 'Message personnel'), 'Joyeux anniversaire !');
      await _tapButton(tester, 'Continuer vers le paiement');

      expect(api.purchases, [
        {'buyer_name': 'Alice Martin', 'buyer_email': 'alice@example.com', 'amount': 5000, 'beneficiary_name': 'Bob', 'message': 'Joyeux anniversaire !'},
      ]);
      expect(find.widgetWithText(FilledButton, 'Payer 50 €'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Payer 50 €')).onPressed, isNull, reason: 'the card is not entered yet');
      expectNoOverflow(tester);

      await _completeCard(tester);
      await _tapButton(tester, 'Payer 50 €');

      expect(cards.paid, [('pk_test_vera', 'pi_test_31_secret')]);
      expect(find.text('Merci pour votre achat !'), findsOneWidget);
      expect(find.textContaining('alice@example.com'), findsOneWidget);
      expect(find.textContaining('par email'), findsOneWidget);
      expectNoOverflow(tester);
    });
  });

  testWidgets('a free amount is a whole number of euros from 10 € to 300 €, checked before sending', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);
      await _fillBuyer(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Autre montant'));
      await tester.pumpAndSettle();

      for (final refused in ['9', '301', '25,50', '12.5', 'abc', '']) {
        await tester.enterText(find.widgetWithText(TextFormField, 'Montant en euros *'), refused);
        await _tapButton(tester, 'Continuer vers le paiement');
        expect(find.text('Un nombre entier d\'euros, de 10 € à 300 €'), findsOneWidget, reason: refused);
      }
      expect(api.purchases, isEmpty);

      await tester.enterText(find.widgetWithText(TextFormField, 'Montant en euros *'), '120');
      await _tapButton(tester, 'Continuer vers le paiement');
      expect(api.purchases.single['amount'], 12000);
      expect(find.widgetWithText(FilledButton, 'Payer 120 €'), findsOneWidget);
      expectNoOverflow(tester);
    });
  });

  testWidgets('the name, a valid email and an amount are required', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);

      await tester.enterText(find.widgetWithText(TextFormField, 'Votre email *'), 'alice');
      await _tapButton(tester, 'Continuer vers le paiement');

      expect(find.text('Indiquez votre nom'), findsOneWidget);
      expect(find.text('Indiquez un email valide.'), findsOneWidget);
      expect(find.text('Choisissez un montant'), findsOneWidget);
      expect(api.purchases, isEmpty);
    });
  });

  for (final email in ['alice+cadeau@example.com', 'alice@example.photography']) {
    testWidgets('any email the API accepts is accepted, as $email', (tester) async {
      final api = GiftVoucherApi();
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);
        await tester.enterText(find.widgetWithText(TextFormField, 'Votre nom *'), 'Alice Martin');
        await tester.enterText(find.widgetWithText(TextFormField, 'Votre email *'), email);
        await tester.tap(find.widgetWithText(ChoiceChip, '50 €'));
        await _tapButton(tester, 'Continuer vers le paiement');

        expect(api.purchases.single['buyer_email'], email);
      });
    });
  }

  testWidgets('a card payment that does not succeed says so and can be tried again', (tester) async {
    final api = GiftVoucherApi();
    final cards = FakeCardPayments()..outcome = CardPaymentOutcome.notCompleted;
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone, cardPayments: cards);
      await _fillBuyer(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, '20 €'));
      await _tapButton(tester, 'Continuer vers le paiement');
      await _completeCard(tester);

      await _tapButton(tester, 'Payer 20 €');
      expect(find.textContaining('Le paiement n\'a pas abouti'), findsOneWidget);
      expect(find.text('Merci pour votre achat !'), findsNothing);

      cards.outcome = CardPaymentOutcome.succeeded;
      await _tapButton(tester, 'Payer 20 €');
      expect(find.text('Merci pour votre achat !'), findsOneWidget);
      expect(cards.paid, hasLength(2));
    });
  });

  testWidgets('a card payment failing says so', (tester) async {
    final api = GiftVoucherApi();
    final cards = FakeCardPayments()..failure = Exception('card_declined');
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone, cardPayments: cards);
      await _fillBuyer(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, '20 €'));
      await _tapButton(tester, 'Continuer vers le paiement');
      await _completeCard(tester);

      await _tapButton(tester, 'Payer 20 €');

      expect(find.textContaining('Le paiement a échoué'), findsOneWidget);
      expect(find.text('Merci pour votre achat !'), findsNothing);
    });
  });

  testWidgets('without a collector, the purchase is announced unavailable and no form is shown', (tester) async {
    final api = GiftVoucherApi(available: false);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);

      expect(find.textContaining('momentanément indisponible'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Continuer vers le paiement'), findsNothing);
      expectNoOverflow(tester);
    });
  });

  testWidgets('the purchase refused as unavailable when sent is told', (tester) async {
    final api = GiftVoucherApi(purchaseRefusal: refusal(409, 'gift_vouchers_unavailable'));
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);
      await _fillBuyer(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, '30 €'));
      await _tapButton(tester, 'Continuer vers le paiement');

      expect(find.textContaining('momentanément indisponible'), findsOneWidget);
      expect(find.textContaining('Payer'), findsNothing);
    });
  });

  testWidgets('too many purchases started from the connection tell to wait, not to check a code', (tester) async {
    final api = GiftVoucherApi(purchaseRefusal: refusal(429, 'too_many_attempts'));
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);
      await _fillBuyer(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, '30 €'));
      await _tapButton(tester, 'Continuer vers le paiement');

      expect(find.textContaining('Trop d\'achats ont été commencés depuis votre connexion'), findsOneWidget);
      expect(find.textContaining('codes'), findsNothing);
      expect(find.textContaining('Payer'), findsNothing);
      expectNoOverflow(tester);
    });
  });

  testWidgets('the texts printed on the voucher stop at what fits its page, the message with a counter', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);

      expect(find.text('0/300'), findsOneWidget, reason: 'the message tells how much is left');
      await tester.enterText(find.widgetWithText(TextFormField, 'Votre nom *'), 'n' * 70);
      await tester.enterText(find.widgetWithText(TextFormField, 'Votre email *'), 'alice@example.com');
      await tester.tap(find.widgetWithText(ChoiceChip, '50 €'));
      await tester.enterText(find.widgetWithText(TextFormField, 'Nom du bénéficiaire'), 'b' * 70);
      await tester.enterText(find.widgetWithText(TextFormField, 'Message personnel'), 'm' * 350);
      await tester.pump();
      expect(find.text('300/300'), findsOneWidget);
      await _tapButton(tester, 'Continuer vers le paiement');

      expect(api.purchases.single, {
        'buyer_name': 'n' * 60,
        'buyer_email': 'alice@example.com',
        'amount': 5000,
        'beneficiary_name': 'b' * 60,
        'message': 'm' * 300,
      });
      expectNoOverflow(tester);
    });
  });

  for (final (field, label, limit) in [
    ('buyer_name', 'Votre nom *', 60),
    ('beneficiary_name', 'Nom du bénéficiaire', 60),
    ('message', 'Message personnel', 300),
  ]) {
    testWidgets('a $field refused as too long by the API is told on its field', (tester) async {
      final api = GiftVoucherApi(purchaseRefusal: json({'status': 'invalid request', 'error': '$field is limited to $limit characters'}, status: 400));
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);

        await _fillBuyer(tester);
        await tester.tap(find.widgetWithText(ChoiceChip, '50 €'));
        await _tapButton(tester, 'Continuer vers le paiement');

        expect(find.descendant(of: find.widgetWithText(TextFormField, label), matching: find.text('$limit caractères au plus.')), findsOneWidget);
        expect(find.textContaining('Une erreur est survenue'), findsNothing);
      });
    });
  }
}
