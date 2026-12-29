import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'gift_voucher_api.dart';
import '../support/fields.dart';

/// Every screen of the gift vouchers, at 390 px, with the longest content they may show: none overflows (App-32).
/// The screens reached by a journey (payment of a reservation, recredit, success of a purchase) are checked at 390 px
/// by the tests of those journeys.

const _longTitle = 'Grande balade naturaliste à la découverte des champignons et des lichens de la forêt de Paimpont';
const _longName = 'Marie-Bérénice de La Tour-d\'Auvergne-Lauraguais';
const _longEmail = 'marie-berenice.de-la-tour-dauvergne-lauraguais@association-des-amis-de-broceliande.example.com';
const _bigAmount = 123456789;

final _paymentsAdmin = AuthedUser(
  user: const User(
    1,
    email: 'admin@example.com',
    roles: ['admin'],
    permissions: ['create:ramble', 'update:ramble', 'delete:ramble', 'view:all-registrations', 'manage:payments'],
  ),
  token: 'admin-token',
);

Map<String, Object?> _longLine(int id, {String kind = 'use', int amount = _bigAmount}) =>
    debtLine(id, kind: kind, amount: amount, rambleTitle: _longTitle, code: 'ABCD-EFGH-JKMN-PQRS-TUVW');

Map<String, Object?> _longBalance(int guideId, {int collectorId = 7}) => guideBalance(
  guideId,
  _longName,
  [_longLine(1), _longLine(2, kind: 'adjustment', amount: -_bigAmount)],
  collectorId: collectorId,
  collectorName: _longName,
);

List<Map<String, Object?>> _longPayouts() => [
  {...payout(1, guideName: _longName, amount: _bigAmount), 'collector_name': _longName},
  {...payout(2, guideName: _longName, amount: _bigAmount, cancelled: true), 'collector_name': _longName},
];

Map<String, Object?> _longVoucher() => {
  ...managedVoucher(
    1,
    'ABCD-EFGH-JKMN-PQRS',
    initialAmount: _bigAmount,
    balance: _bigAmount,
    buyerEmail: _longEmail,
    uses: [managedUse(1, amount: _bigAmount, recredited: 1234567, rambleTitle: _longTitle, guideName: _longName)],
  ),
  'buyer_name': _longName,
  'beneficiary_name': _longName,
  'message': 'Joyeux anniversaire ! ' * 20,
};

GiftVoucherApi _longApi() => GiftVoucherApi(
  rambles: [balade(1, inDays: 2)],
  guides: [vera.copyWith(paymentEnabled: true), val.copyWith(paymentEnabled: true)],
  collectorId: 7,
  myGuide: val,
  access: const {'manage': true, 'offer': true},
  managed: [
    _longVoucher(),
    managedVoucher(
      2,
      'OFRT-WXYZ-2345-6789',
      kind: 'offered',
      initialAmount: _bigAmount,
      recipientEmail: _longEmail,
      cancellationReason: 'Fraude ' * 30,
      status: 'cancelled',
    ),
  ],
  vouchers: [voucherBalance('ABCD-EFGH-JKMN-PQRS', initialAmount: _bigAmount, balance: _bigAmount, status: 'exhausted')],
  // Two collectors: an admin sees who owes each debt.
  debts: {
    'debts': [_longBalance(8), _longBalance(9, collectorId: 10)],
    'offered': [_longBalance(8)],
  },
  payouts: _longPayouts(),
  owed: {
    'due': [_longBalance(8), _longBalance(8, collectorId: 10)],
    'payouts': _longPayouts(),
    'offered': [_longBalance(8)],
  },
);

Future<void> _scrollThrough(WidgetTester tester) async {
  for (final scrollable in find.byType(Scrollable).evaluate().toList()) {
    final state = (scrollable as StatefulElement).state as ScrollableState;
    if (state.position.axis != Axis.vertical || !state.position.hasContentDimensions) continue;
    state.position.jumpTo(state.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expectNoOverflow(tester);
  }
}

void main() {
  for (final (location, user, shown) in [
    ('/admin', _paymentsAdmin, 'Bons cadeaux'),
    ('/admin/bons-cadeaux', _paymentsAdmin, 'ABCD-EFGH-JKMN-PQRS'),
    ('/admin/bons-cadeaux/1', _paymentsAdmin, _longTitle),
    ('/admin/bons-cadeaux/2', _paymentsAdmin, 'OFRT-WXYZ-2345-6789'),
    ('/admin/bons-cadeaux/offrir', _paymentsAdmin, 'Offrir le bon'),
    ('/admin/bons-cadeaux/reversements', _paymentsAdmin, 'Dû par $_longName'),
    ('/admin/bons-cadeaux/reversements/nouveau?collecteur=7&guide=8', _paymentsAdmin, 'Reversement à $_longName'),
    ('/admin/parametres', _paymentsAdmin, 'Vera Lemoine'),
    ('/admin/mon-profil/bons-cadeaux', guide, 'Dû par $_longName'),
  ]) {
    testWidgets('$location holds at 390 px with long content', (tester) async {
      final api = _longApi();
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: location, user: user, size: phone);

        expect(currentLocation(tester), location);
        expect(find.text(shown, skipOffstage: false), findsWidgets);
        expectNoOverflow(tester);
        await _scrollThrough(tester);
      });
    });
  }

  testWidgets('the cancellation of a voucher and of a payout hold at 390 px', (tester) async {
    final api = _longApi();
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/1', user: _paymentsAdmin, size: phone);
      final cancelVoucher = find.widgetWithText(OutlinedButton, 'Annuler le bon');
      await tester.ensureVisible(cancelVoucher);
      await tester.pumpAndSettle();
      await tester.tap(cancelVoucher);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expectNoOverflow(tester);

      await pumpManagementApp(tester, api: api, location: '/admin/bons-cadeaux/reversements', user: _paymentsAdmin, size: phone);
      final cancelPayout = find.widgetWithText(TextButton, 'Annuler');
      await tester.ensureVisible(cancelPayout);
      await tester.pumpAndSettle();
      await tester.tap(cancelPayout);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      expectNoOverflow(tester);
    });
  });

  for (final available in [true, false]) {
    testWidgets('the purchase of a voucher holds at 390 px ${available ? 'when available' : 'when unavailable'}', (tester) async {
      final api = _longApi()..available = available;
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau', size: phone);

        expectNoOverflow(tester);
        await _scrollThrough(tester);
      });
    });
  }

  testWidgets('the balance of a voucher holds at 390 px with a large amount', (tester) async {
    final api = _longApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

      await tester.enterText(fieldNamed('Code du bon'), 'ABCD-EFGH-JKMN-PQRS');
      final button = find.widgetWithText(OutlinedButton, 'Voir le solde');
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.text('Épuisé'), findsOneWidget);
      expectNoOverflow(tester);
      await _scrollThrough(tester);
    });
  });
}
