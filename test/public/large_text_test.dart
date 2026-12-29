import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../reservations/booker_app.dart';
import '../support/fonts.dart';
import '../support/large_text.dart';
import 'public_app.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final (name, size) in [('on a phone', phone), ('on desktop', desktop)]) {
    for (final location in ['/', '/balades', '/balades/1', '/balades/1/reserver', '/bon-cadeau', '/connexion', '/mes-reservations', '/nulle-part']) {
      testWidgets('with a text twice as large $name, $location cuts no word', (tester) async {
        final ramble = balade(1, inDays: 10, title: 'Initiation à la cueillette des champignons', location: 'Forêt domaniale de Rennes').copyWith(
          prices: const [
            RamblePrice(label: 'Adulte', amount: 12),
            RamblePrice(label: 'Enfant (moins de 12 ans)', amount: 6),
          ],
        );
        final api = FakeApi(rambles: [ramble]);
        await withFakeApi(
          api,
          () => atTwiceTheText(tester, () async {
            await pumpPublicApp(tester, api: api, location: location, size: size);
            // The code of the voucher is part of a drawing, that says nothing the form does not
            expect(unreadableTexts(tester).difference({'left out: XXXX-XXXX-XXXX-XXXX', 'broken: XXXX-XXXX-XXXX-XXXX'}), isEmpty);
            expectNoOverflow(tester);
          }),
        );
      });
    }

    testWidgets('with a text twice as large $name, the reservations of a booker cut no word', (tester) async {
      final api = BookerApi(ramble: publicBalade(), bookings: [bookerReservation()]);
      await withFakeApi(
        api,
        () => atTwiceTheText(tester, () async {
          await pumpManagementApp(tester, api: api, location: '/mes-reservations', user: booker, size: size);
          // The code of the voucher is part of a drawing, that says nothing the form does not
          expect(unreadableTexts(tester).difference({'left out: XXXX-XXXX-XXXX-XXXX', 'broken: XXXX-XXXX-XXXX-XXXX'}), isEmpty);
          expectNoOverflow(tester);
        }),
      );
    });
  }

  testWidgets('with a text twice as large, the tariffs of the booking start on the same edge', (tester) async {
    final ramble = balade(1, inDays: 10).copyWith(
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant (moins de 12 ans)', amount: 6),
      ],
    );
    final api = FakeApi(rambles: [ramble]);
    await withFakeApi(
      api,
      () => atTwiceTheText(tester, () async {
        await pumpPublicApp(tester, api: api, location: '/balades/1/reserver', size: phone);
        double left(String words) => tester.getTopLeft(find.text(words).first).dx;
        expect(left('Adulte'), left('Enfant (moins de 12 ans)'));
      }),
    );
  });
}
