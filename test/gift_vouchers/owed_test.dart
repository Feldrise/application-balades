import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart' show expectNoOverflow;
import 'gift_voucher_api.dart';

/// The code of a voucher as the API shows it to the guide owed: hidden but its last 4 characters.
const _masked = '****-****-****-PQRS';

/// Vera owes Val a use of 25\u00a0€ and a recredit of a use paid out (-5\u00a0€), paid him 30\u00a0€ on 1 December, and an offered
/// voucher paid him 20\u00a0€.
Map<String, Object?> _owed() => {
  'due': [
    guideBalance(8, 'Val Morin', [debtLine(1, rambleTitle: 'Plantes sauvages', code: _masked), debtLine(2, kind: 'adjustment', amount: -500, code: _masked)]),
  ],
  'payouts': [
    payout(
      1,
      paidOn: '2026-12-01',
      amount: 3000,
      lines: [debtLine(91, amount: 3000, code: _masked)],
    ),
  ],
  'offered': [
    guideBalance(8, 'Val Morin', [debtLine(4, amount: 2000, rambleTitle: 'Balade du jeu concours', code: _masked)]),
  ],
};

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('a guide sees from his profile what he is owed, what was paid out to him, and apart what offered vouchers paid $name', (tester) async {
      final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], myGuide: val, owed: _owed());
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin/mon-profil', user: guide, size: size);

        await _tap(tester, find.text('Bons cadeaux : ce qui m\'est dû'));

        expect(currentLocation(tester), '/admin/mon-profil/bons-cadeaux');
        expect(find.text('Dû par Vera Lemoine'), findsOneWidget);
        expect(find.text('20\u00a0€'), findsWidgets);
        expect(find.textContaining('Plantes sauvages'), findsOneWidget);
        expect(find.textContaining(_masked), findsWidgets, reason: 'the guide owed sees the codes hidden but their last 4 characters');
        expect(find.textContaining('ABCD'), findsNothing);
        expect(find.textContaining('Recrédit après reversement'), findsOneWidget);
        expect(find.text('-5\u00a0€'), findsOneWidget);
        expect(find.text('Reversements reçus'), findsOneWidget);
        expect(find.textContaining('Virement du 01/12/2026'), findsOneWidget);
        expect(find.text('30\u00a0€'), findsOneWidget);
        expect(find.text('Payé par bons offerts'), findsOneWidget);
        expect(find.textContaining('Hors reversements'), findsOneWidget);
        expect(find.textContaining('Balade du jeu concours'), findsOneWidget);
        expect(find.widgetWithText(TextButton, 'Annuler'), findsNothing, reason: 'a guide does not cancel a payout made to him');
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('a guide who is owed nothing is told so', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], myGuide: val, owed: const {'due': [], 'payouts': [], 'offered': []});
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/mon-profil/bons-cadeaux', user: guide, size: phone);

      expect(find.text('Rien ne vous est dû pour le moment.'), findsOneWidget);
      expect(find.text('Aucun reversement reçu.'), findsOneWidget);
      expect(find.text('Aucune balade payée par un bon offert.'), findsOneWidget);
      expectNoOverflow(tester);
    });
  });
}
