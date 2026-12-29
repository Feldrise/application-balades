import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart' show expectNoOverflow;
import 'gift_voucher_api.dart';

const _collecting = {'manage': true, 'offer': true};

final _today = Clock.fixed(DateTime(2026, 12, 5, 10));

/// Vera owes Val two uses (25\u00a0€ and 15\u00a0€), and Tom gave back more than he is owed (-10\u00a0€); an offered voucher paid
/// 20\u00a0€ to Val.
Map<String, Object?> _debts() => {
  'debts': [
    guideBalance(9, 'Tom Durand', [debtLine(3, kind: 'adjustment', amount: -1000, rambleTitle: 'Oiseaux du lac')]),
    guideBalance(8, 'Val Morin', [debtLine(1), debtLine(2, amount: 1500, rambleTitle: 'Plantes sauvages')]),
  ],
  'offered': [
    guideBalance(8, 'Val Morin', [debtLine(4, amount: 2000, rambleTitle: 'Balade du jeu concours')]),
  ],
};

GiftVoucherApi _api({Map<String, Object?>? debts, List<Map<String, Object?>> payouts = const []}) =>
    GiftVoucherApi(rambles: [balade(1, inDays: 2)], access: _collecting, debts: debts ?? _debts(), payouts: payouts);

Future<void> _tap(WidgetTester tester, Finder button) async {
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the collector sees what he owes each guide, a negative total included, and apart the offered vouchers $name', (tester) async {
      final api = _api(
        payouts: [
          payout(1, paidOn: '2026-12-01', amount: 3000),
          payout(2, guideName: 'Tom Durand', guideId: 9, paidOn: '2026-11-20', cancelled: true),
        ],
      );
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux', user: guide, size: size);

        await _tap(tester, find.text('Reversements'));

        expect(currentLocation(tester), '/admin/bons-cadeaux/reversements');
        expect(find.text('À reverser'), findsOneWidget);
        expect(find.text('Val Morin'), findsWidgets);
        expect(find.text('40\u00a0€'), findsOneWidget);
        expect(find.textContaining('Plantes sauvages'), findsOneWidget);
        expect(find.text('Tom Durand'), findsWidgets);
        expect(find.text('-10\u00a0€'), findsWidgets);
        expect(find.textContaining('Recrédit après reversement'), findsOneWidget);
        expect(find.textContaining('Bons offerts'), findsOneWidget);
        expect(find.textContaining('Hors total'), findsOneWidget);
        expect(find.textContaining('Balade du jeu concours'), findsOneWidget);
        expect(find.text('Historique des reversements'), findsOneWidget);
        expect(find.textContaining('01/12/2026'), findsOneWidget);
        expect(find.text('30\u00a0€'), findsOneWidget);
        expect(find.text('Annulé'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });

    testWidgets('the collector records a payout of the lines checked, every one by default $name', (tester) async {
      final api = _api();
      await withFakeApi(api, () async {
        await withClock(_today, () async {
          await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements', user: guide, size: size);

          await _tap(tester, find.byKey(const Key('pay-out-7-8')));

          expect(currentLocation(tester), '/admin/bons-cadeaux/reversements/nouveau?collecteur=7&guide=8');
          expect(find.text('Reversement à Val Morin'), findsOneWidget);
          expect(find.text('05/12/2026'), findsOneWidget);
          expect(tester.widgetList<CheckboxListTile>(find.byType(CheckboxListTile)).map((c) => c.value), [true, true]);
          expect(find.text('Montant du reversement : 40\u00a0€'), findsOneWidget);
          expectNoOverflow(tester);

          await _tap(tester, find.widgetWithText(CheckboxListTile, 'Plantes sauvages', skipOffstage: false).first);
          expect(find.text('Montant du reversement : 25\u00a0€'), findsOneWidget);

          await _tap(tester, find.widgetWithText(FilledButton, 'Enregistrer le reversement'));

          expect(api.payoutsSent.single, {
            'collector_guide_id': 7,
            'guide_id': 8,
            'paid_on': '2026-12-05',
            'use_ids': [1],
            'adjustment_ids': [],
          });
          expect(find.text('Reversement de 25\u00a0€ enregistré'), findsOneWidget);
          expect(currentLocation(tester), '/admin/bons-cadeaux/reversements');
          expectNoOverflow(tester);
        });
      });
    });
  }

  testWidgets('a payout must amount to more than 0 once the adjustments are deducted', (tester) async {
    final api = _api();
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements/nouveau?collecteur=7&guide=9', user: guide, size: phone);

      expect(find.text('Reversement à Tom Durand'), findsOneWidget);
      expect(find.text('Montant du reversement : -10\u00a0€'), findsOneWidget);
      expect(find.textContaining('doit être positif'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Enregistrer le reversement')).onPressed, isNull);
      expectNoOverflow(tester);
    });
  });

  testWidgets('a payout refused because a line was settled meanwhile is told', (tester) async {
    final api = _api()..payoutRefusal = refusal(409, 'payout_line_unavailable');
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements/nouveau?collecteur=7&guide=8', user: guide, size: phone);

      await _tap(tester, find.widgetWithText(FilledButton, 'Enregistrer le reversement'));

      expect(find.textContaining('déjà été reversée'), findsOneWidget);
      expect(currentLocation(tester), '/admin/bons-cadeaux/reversements/nouveau?collecteur=7&guide=8');
    });
  });

  testWidgets('the collector cancels a payout recorded by mistake, once told its lines are due again', (tester) async {
    final api = _api(payouts: [payout(1, paidOn: '2026-12-01', amount: 3000)]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements', user: guide, size: phone);

      await _tap(tester, find.widgetWithText(TextButton, 'Annuler'));
      expect(find.textContaining('redeviendront dues'), findsOneWidget);

      await _tap(tester, find.widgetWithText(FilledButton, 'Annuler le reversement'));

      expect(api.payoutCancellations, [1]);
      expect(find.text('Reversement annulé'), findsOneWidget);
      expect(find.text('Annulé'), findsOneWidget);
      expect(find.widgetWithText(TextButton, 'Annuler'), findsNothing);
      expectNoOverflow(tester);
    });
  });

  testWidgets('nothing to pay out is told', (tester) async {
    final api = _api(debts: {'debts': [], 'offered': []});
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements', user: guide, size: phone);

      expect(find.text('Rien à reverser'), findsOneWidget);
      expect(find.text('Aucun reversement enregistré.'), findsOneWidget);
    });
  });

  testWidgets('a guide who is not a collector does not get the payouts', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], debts: _debts());
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements', user: guide, size: phone);

      expect(find.text('Val Morin'), findsNothing);
      expect(find.textContaining('réservés au guide encaisseur'), findsOneWidget);
      expect(api.requests.where((r) => r.url.path.contains('/debts') || r.url.path.contains('/payouts')), isEmpty);
    });
  });
}
