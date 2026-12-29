import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../gift_vouchers/gift_voucher_api.dart';
import '../support/keyboard.dart';
import 'management_app.dart';

final _paymentsAdmin = AuthedUser(
  user: const User(1, email: 'admin@example.com', roles: ['admin'], permissions: ['view:all-registrations', 'manage:payments']),
  token: 'admin-token',
);

void main() {
  testWidgets('a place of the menu reached with the keyboard tells so to a screen reader', (tester) async {
    final semantics = tester.ensureSemantics();
    final api = FakeApi(rambles: [balade(1, inDays: 2)]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin', user: admin, size: desktop);
      final entry = find.bySemanticsLabel('Réservations');
      expect(tester.getSemantics(entry), isSemantics(label: 'Réservations', isLink: true, isFocusable: true, isFocused: false, hasTapAction: true));
      while (!focusedWords().contains('Réservations')) {
        await tabThrough(tester, 1);
      }
      expect(tester.getSemantics(entry), isSemantics(label: 'Réservations', isFocused: true));
    });
    semantics.dispose();
  });

  for (final (name, size) in [('on desktop', desktop), ('on a phone', phone)]) {
    testWidgets('$name, Tab leaves the only field of the settings for the menu, and comes back', (tester) async {
      final api = GiftVoucherApi(rambles: [balade(1, inDays: 2)], guides: [vera.copyWith(paymentEnabled: true)]);
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin/parametres', user: _paymentsAdmin, size: size);
        await tabThrough(tester, 1);
        final stops = await tabThrough(tester, 24);
        for (final words in ['Balades', 'Réservations', 'Guides', 'Paramètres']) {
          expect(stops.where((stop) => stop.contains(words)).length, greaterThan(1), reason: '« $words » twice in $stops');
        }
        expect(stops.where((stop) => stop.contains('Aucun guide encaisseur')).length, greaterThan(1), reason: '$stops');
      });
    });
  }

  testWidgets('the headings that sort and the boxes of the reservations show where the keyboard is', (tester) async {
    final api = FakeApi(
      rambles: [balade(1, inDays: 2)],
      reservations: [
        reservation(12, participants: [participant(1, 'Claire', 'Martin', isBooker: true)]),
      ],
    );
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/admin/reservations', user: admin, size: desktop);
      await tabTo(tester, 'Filtres');
      expect(ringShows(), isFalse, reason: 'its own outline, of the theme');
      await tabThrough(tester, 1);
      expect(ringShows(), isTrue, reason: 'every reservation: ${focusedWords()}');
      await tabTo(tester, 'Personne qui réserve');
      expect(ringShows(), isTrue, reason: 'the heading that sorts');
      await tabTo(tester, 'Statut');
      expect(ringShows(), isTrue);
    });
  });
}
