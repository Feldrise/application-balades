import 'package:balade/features/gift_vouchers/widgets/ticket_band.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'gift_voucher_api.dart';

Future<void> _lookUp(WidgetTester tester, String code) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Code du bon'), code);
  final button = find.widgetWithText(FilledButton, 'Voir le solde');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    for (final (status, label, balance, usable) in [
      ('active', 'Actif', 3000, true),
      ('expired', 'Expiré', 3000, false),
      ('exhausted', 'Épuisé', 0, false),
      ('cancelled', 'Annulé', 0, false),
    ]) {
      testWidgets('a bearer sees the balance, status, starting amount and validity of a voucher $label $name', (tester) async {
        final api = GiftVoucherApi(
          vouchers: [voucherBalance('ABCD-EFGH-JKMN-PQRS', initialAmount: 5000, balance: balance, expiresAt: '2027-11-30T15:00:00+01:00', status: status)],
        );
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: size);
          expect(find.text('Le solde de votre bon'), findsOneWidget);

          await _lookUp(tester, 'ABCD-EFGH-JKMN-PQRS');

          expect(find.text(label), findsOneWidget);
          expect(find.text(balance == 0 ? 'Solde 0 €' : 'Solde 30 €'), findsOneWidget);
          expect(find.text('sur 50 € au départ'), findsOneWidget);
          expect(find.textContaining('30 novembre 2027'), findsOneWidget);
          expect(find.widgetWithText(CallToActionButton, 'Choisir une balade'), usable ? findsOneWidget : findsNothing);
          expectNoOverflow(tester);
        });
      });
    }
  }

  testWidgets('« Choisir une balade » leads an active voucher to the programme', (tester) async {
    final api = GiftVoucherApi(vouchers: [voucherBalance('ABCD-EFGH-JKMN-PQRS')]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);
      await _lookUp(tester, 'ABCD-EFGH-JKMN-PQRS');

      final choose = find.widgetWithText(CallToActionButton, 'Choisir une balade');
      await tester.ensureVisible(choose);
      await tester.pumpAndSettle();
      await tester.tap(choose);
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/balades');
    });
  });

  testWidgets('the code is sent as typed, whatever its case, spaces and dashes', (tester) async {
    final api = GiftVoucherApi(vouchers: [voucherBalance('ABCD-EFGH-JKMN-PQRS')]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

      await _lookUp(tester, ' abcd efgh-jkmnPQRS ');

      expect(api.lookups.single['code'], ' abcd efgh-jkmnPQRS ');
      expect(find.text('Actif'), findsOneWidget);
    });
  });

  testWidgets('an unknown code is told', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

      await _lookUp(tester, 'WXYZ-WXYZ-WXYZ-WXYZ');

      expect(find.textContaining('Aucun bon cadeau ne correspond à ce code'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^Solde \d')), findsNothing);
    });
  });

  testWidgets('too many unknown codes tried tell to wait', (tester) async {
    final api = GiftVoucherApi(lookupRefusal: refusal(429, 'too_many_attempts'));
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

      await _lookUp(tester, 'ABCD-EFGH-JKMN-PQRS');

      expect(find.textContaining('Réessayez dans une heure'), findsOneWidget);
      expectNoOverflow(tester);
    });
  });

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the gift voucher page looks up a balance at its bottom, and « J\'ai reçu un bon » leads there $name', (tester) async {
      final api = GiftVoucherApi(vouchers: [voucherBalance('ABCD-EFGH-JKMN-PQRS', balance: 3000)]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: size);

        await tester.tap(find.text('J\'ai reçu un bon'));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.text('Consultez son solde')).top, inInclusiveRange(0, size.height), reason: 'scrolled down to the balance');

        await _lookUp(tester, 'ABCD-EFGH-JKMN-PQRS');
        expect(find.text('Solde 30 €'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('the balance page leads to the gift voucher', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

      final link = find.widgetWithText(ArrowLink, 'Offrir un bon cadeau');
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/bon-cadeau');
    });
  });
}
