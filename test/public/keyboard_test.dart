import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../support/keyboard.dart';
import 'public_app.dart';

/// Expects [words] among [stops], one after the other.
void expectInOrder(List<String> stops, List<String> words) {
  var from = 0;
  for (final word in words) {
    final next = stops.indexWhere((stop) => stop.contains(word), from);
    expect(next, isNonNegative, reason: '« $word » after stop $from of $stops');
    from = next + 1;
  }
}

void main() {
  testWidgets('the choices, the days and the next balades of the guides take the focus for a screen reader too', (tester) async {
    final semantics = tester.ensureSemantics();
    final api = FakeApi(
      rambles: [
        balade(
          1,
          inDays: 3,
          guides: const [Guide(2, firstName: 'Vera', lastName: 'Lorenzetti', email: 'vera@example.com', isActive: true)],
        ),
      ],
    );
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades', size: desktop);
      for (final name in ['Rennes', RegExp(r'^\w+ \d+ \w+, 1 balade$')]) {
        expect(tester.getSemantics(find.bySemanticsLabel(name)), isSemantics(isButton: true, isFocusable: true, hasTapAction: true), reason: '$name');
      }
      await pumpPublicApp(tester, api: api, location: '/', size: desktop);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Sa prochaine balade, avec Vera'))),
        isSemantics(isLink: true, isFocusable: true, hasTapAction: true),
      );
    });
    semantics.dispose();
  });

  testWidgets('on desktop, Tab goes through the top bar, then the page, and comes back to the top', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/', size: desktop);
      final stops = await tabThrough(tester, 60);
      expectInOrder(stops, [
        'Aller au contenu',
        'Accueil',
        'Balades',
        'Mes réservations',
        'Vous êtes guide ?',
        'Offrir un bon cadeau',
        'Voir les balades',
        'Instagram',
        'Aller au contenu',
        'Accueil',
        'Voir les balades',
      ]);
    });
  });

  testWidgets('Shift+Tab goes back from the page to the top bar', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/', size: desktop);
      await tabThrough(tester, 7);
      expect(focusedWords(), contains('Voir les balades'));
      expect((await tabThrough(tester, 1, backwards: true)).single, contains('Offrir un bon cadeau'));
    });
  });

  testWidgets('on a phone, Tab reaches « Menu » before the page', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/', size: phone);
      expectInOrder(await tabThrough(tester, 4), ['Aller au contenu', 'Accueil', 'Menu', 'Voir les balades']);
    });
  });

  testWidgets('the programme is gone through column by column: every filter, then the list', (tester) async {
    final api = FakeApi(
      rambles: [
        balade(1, inDays: 0 + 3),
        balade(2, inDays: 4, title: 'Oiseaux du canal'),
      ],
    );
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades', size: desktop);
      expectInOrder(await tabThrough(tester, 20), ['champ Rechercher une balade', 'Rennes', 'Brocéliande', 'Mois suivant', 'Vera', 'Sortie champignons']);
    });
  });

  testWidgets('on a phone, the booking goes through every field, then « Réserver », once', (tester) async {
    final api = FakeApi(
      rambles: [
        balade(1, inDays: 10).copyWith(prices: const [RamblePrice(label: 'Adulte', amount: 12)]),
      ],
    );
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades/1/reserver', size: phone);
      final stops = await tabThrough(tester, 14);
      expectInOrder(stops, ['champ Prénom', 'champ Nom', 'champ Votre email', 'champ Téléphone', 'Réserver', 'contact@baladeecologique.com']);
      expect(stops.where((stop) => stop == 'Réserver'), hasLength(1), reason: '$stops');
    });
  });

  testWidgets('the counters and the box to tick show where the keyboard is', (tester) async {
    final api = FakeApi(
      rambles: [
        balade(1, inDays: 10).copyWith(prices: const [RamblePrice(label: 'Adulte', amount: 12)], maxParticipantsPerReservation: 10),
      ],
    );
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades/1/reserver', size: phone);
      for (final control in ['Ajouter une personne', 'Je participe moi-même']) {
        await tabTo(tester, control);
        expect(ringShows(), isTrue, reason: control);
      }
    });
  });

  testWidgets('on a phone, what is wrong with the first field shows above the booking bar', (tester) async {
    final api = FakeApi(
      rambles: [
        balade(1, inDays: 10).copyWith(
          prices: const [
            RamblePrice(label: 'Adulte', amount: 12),
            RamblePrice(label: 'Enfant', amount: 6),
          ],
        ),
      ],
    );
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades/1/reserver', size: phone);
      final send = find.widgetWithText(InkWell, 'Réserver').last;
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(focusedWords(), 'champ Prénom');
      expect(tester.getRect(find.text('Prénom requis')).bottom, lessThan(tester.getRect(send).top - 12));
    });
  });
}
