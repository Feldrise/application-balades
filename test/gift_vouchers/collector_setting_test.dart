import 'dart:convert';

import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'gift_voucher_api.dart';

final _paymentsAdmin = AuthedUser(
  user: const User(1, email: 'admin@example.com', roles: ['admin'], permissions: ['create:ramble', 'update:ramble', 'delete:ramble', 'view:all-registrations', 'manage:payments']),
  token: 'admin-token',
);

final _guides = [vera.copyWith(paymentEnabled: true), val.copyWith(paymentEnabled: true), const Guide(9, firstName: 'Léa', lastName: 'Sans Stripe', email: 'lea@example.com', isActive: true)];

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.descendant(of: find.byWidgetPredicate((w) => w is ManagementMenu), matching: find.text('Paramètres')));
  await tester.pumpAndSettle();
}

Future<void> _choose(WidgetTester tester, String guide) async {
  await tester.tap(find.byKey(const Key('gift-voucher-collector')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(guide).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('an admin designates the collector among the guides with online payment $name', (tester) async {
      final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], guides: _guides, collectorId: 7);
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin', user: _paymentsAdmin, size: size);
        await _openSettings(tester);

        expect(currentLocation(tester), '/admin/parametres');
        expect(find.text('Guide encaisseur des bons cadeaux'), findsOneWidget);
        expect(find.text('Vera Lemoine'), findsOneWidget, reason: 'the current collector');

        await tester.tap(find.byKey(const Key('gift-voucher-collector')));
        await tester.pumpAndSettle();
        expect(find.text('Val Morin'), findsWidgets);
        expect(find.text('Léa Sans Stripe'), findsNothing, reason: 'Léa has no online payment');
        await tester.tap(find.text('Val Morin').last);
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
        await tester.pumpAndSettle();

        final put = api.requests.where((r) => r.method == 'PUT' && r.url.path.endsWith('/gift-vouchers/collector')).single;
        expect(jsonDecode(put.body), {'guide_id': 8});
        expect(put.headers['Authorization'], 'Bearer admin-token');
        expect(find.text('Guide encaisseur enregistré'), findsOneWidget);
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('a designation refused by the API is told', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], guides: _guides, collectorRefusal: refusal(409, 'collector_without_online_payment'));
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/parametres', user: _paymentsAdmin, size: phone);

      expect(find.text('Aucun guide encaisseur'), findsOneWidget);
      await _choose(tester, 'Vera Lemoine');
      await tester.tap(find.widgetWithText(FilledButton, 'Enregistrer'));
      await tester.pumpAndSettle();

      expect(find.textContaining('n\'a pas le paiement en ligne'), findsOneWidget);
    });
  });

  testWidgets('an admin not allowed to manage payments does not get the settings', (tester) async {
    final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], guides: _guides);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin', user: admin, size: desktop);

      expect(find.text('Paramètres'), findsNothing);
    });
  });
}
