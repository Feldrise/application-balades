import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:flutter_test/flutter_test.dart';

import '../public/public_app.dart';
import '../support/fonts.dart';
import '../support/large_text.dart';
import 'management_app.dart';

/// An admin with every place of the menu.
final _admin = AuthedUser(
  user: User(1, email: 'admin@example.com', roles: const ['admin'], permissions: [...admin.user.permissions, 'manage:payments']),
  token: 'admin-token',
);

FakeApi _api() => FakeApi(
  guides: const [vera],
  rambles: [
    balade(1, inDays: 3, title: 'À la découverte des champignons d\'hiver', location: 'Étang des Gayeulles, Rennes').copyWith(
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant (moins de 12 ans)', amount: 6),
      ],
    ),
  ],
  reservations: [
    for (final (i, status) in ['pending', 'confirmed', 'waiting_list', 'cancelled'].indexed)
      reservation(
        12 + i,
        status: status,
        participants: [participant(1 + i, 'Dominique', 'Inventée', isBooker: true)],
        ramble: {'title': 'À la découverte des champignons d\'hiver', 'date': '2027-01-09T13:00:00Z', 'location': 'Rennes'},
      ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  for (final (name, size) in [('on a phone', phone), ('on desktop', desktop)]) {
    for (final location in ['/admin', '/admin/reservations', '/admin/balade/1', '/admin/modifier-balade/1', '/admin/guides']) {
      testWidgets('with a text twice as large $name, $location cuts no word', (tester) async {
        final api = _api();
        await withFakeApi(
          api,
          () => atTwiceTheText(tester, () async {
            await pumpManagementApp(tester, api: api, location: location, user: _admin, size: size);
            // An address has no words to keep whole
            expect(unreadableTexts(tester).where((text) => !text.contains('https://')), isEmpty);
            expectNoOverflow(tester);
          }),
        );
      });
    }
  }
}
