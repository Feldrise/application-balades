import 'package:balade/features/admin/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'gift_voucher_api.dart';

Future<void> _lookUp(WidgetTester tester, String code) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Code du bon *'), code);
  final button = find.widgetWithText(FilledButton, 'Consulter');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  for (final (status, label, balance) in [('active', 'Actif', 3000), ('expired', 'Expiré', 3000), ('exhausted', 'Épuisé', 0), ('cancelled', 'Annulé', 0)]) {
    testWidgets('a bearer sees the amount, balance, expiry and status of a voucher $label on a 390 px phone', (tester) async {
      final api = GiftVoucherApi(
        vouchers: [voucherBalance('ABCD-EFGH-JKMN-PQRS', initialAmount: 5000, balance: balance, expiresAt: '2027-11-30T15:00:00+01:00', status: status)],
      );
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

        await _lookUp(tester, 'ABCD-EFGH-JKMN-PQRS');

        expect(find.descendant(of: find.byType(ManagementPanel), matching: find.text('ABCD-EFGH-JKMN-PQRS')), findsOneWidget);
        expect(find.text(label), findsOneWidget);
        expect(find.text('Montant initial'), findsOneWidget);
        expect(find.text('50 €'), findsOneWidget);
        expect(find.text('Solde'), findsOneWidget);
        expect(find.text(balance == 0 ? '0 €' : '30 €'), findsOneWidget);
        expect(find.textContaining('30 novembre 2027'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });
  }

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
      expect(find.text('Solde'), findsNothing);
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

  testWidgets('the gift voucher page leads to the balance', (tester) async {
    final api = GiftVoucherApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);

      final link = find.text('Consulter le solde d\'un bon');
      await tester.ensureVisible(link);
      await tester.tap(link);
      await tester.pumpAndSettle();

      expect(currentLocation(tester), '/bon-cadeau/solde');
      expect(find.widgetWithText(TextFormField, 'Code du bon *'), findsOneWidget);
    });
  });
}
