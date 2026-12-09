import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'gift_voucher_api.dart';

/// The gift voucher page shows, in season as out of it, when a voucher serves (the frise) and what for (the univers
/// illustrated by the balades of the past season), and ideas of balades for the amount chosen.

/// Wednesday 9 December 2026: out of season.
final _today = DateTime(2026, 12, 9, 8);

Ramble _priced(int id, String title, {required int inDays, required double adult, bool payment = true}) => balade(id, inDays: inDays, title: title).copyWith(
  paymentEnabled: payment,
  prices: [RamblePrice(label: 'Adulte', amount: adult)],
);

/// Three payable titles: enough to keep the line under the amounts on the programme.
List<Ramble> _season() => [
  _priced(1, 'Sortie champignons', inDays: 3, adult: 12),
  _priced(2, 'Oiseaux du canal', inDays: 5, adult: 15),
  _priced(3, 'Nuit des chouettes', inDays: 8, adult: 25),
];

Future<void> _onPage(WidgetTester tester, List<Ramble> rambles, Future<void> Function() body, {Size size = desktop, String location = '/bon-cadeau'}) =>
    withClock(Clock.fixed(_today), () async {
      final api = GiftVoucherApi(rambles: rambles);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: location, size: size);
        await body();
        expectNoOverflow(tester);
      });
    });

const _steps = ['Aujourd\'hui', 'Au fil de l\'année', 'Surtout de mars à novembre', 'Décembre 2027'];

/// The suggested amount whose accessible label starts with [amount], e.g. « 40 € ».
Finder _amount(String amount) => find.bySemanticsLabel(RegExp('^${RegExp.escape(amount)}, '));

/// An idea under the preview: a balade and the adult places the amount pays on it.
Finder _idea(String title, String places) => find
    .ancestor(
      of: find.text(places),
      matching: find.ancestor(of: find.text(title), matching: find.byType(Row)),
    )
    .first;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, rambles) in [('out of season', <Ramble>[]), ('in season', _season())]) {
    testWidgets('the frise tells when the voucher serves, $name', (tester) async {
      await _onPage(tester, rambles, () async {
        expect(find.text('Quand pourront-ils l\'utiliser ?'), findsOneWidget);
        for (final step in ['Aujourd\'hui', 'Au fil de l\'année', 'Surtout de mars à novembre', 'Décembre 2027']) {
          expect(find.text(step), findsOneWidget, reason: step);
        }
        expect(find.textContaining('au moins un mois avant la date, souvent plus'), findsOneWidget);
        expect(find.textContaining('En 2026 : 85 sorties, dont 74 payables avec un bon.'), findsOneWidget);
      });
    });
  }

  for (final (name, rambles) in [('out of season', <Ramble>[]), ('in season', _season())]) {
    testWidgets('« Ce que le bon leur ouvre » shows the five univers with their 2026 balades, $name', (tester) async {
      await _onPage(tester, rambles, () async {
        expect(find.text('Ce que le bon leur ouvre'), findsOneWidget);
        expect(find.text('Balades proposées en 2026, à titre d\'exemple. Le programme 2027 sera différent, dans le même esprit.'), findsOneWidget);
        for (final univers in [
          'Champignons et cueillette',
          'À la tombée de la nuit',
          'Randonnées naturalistes',
          'Oiseaux et grands animaux',
          'Balades gourmandes',
        ]) {
          expect(find.text(univers), findsOneWidget, reason: univers);
        }
        expect(find.text('Quand la lumière baisse, une autre nature se réveille.'), findsOneWidget);
        expect(find.text('Balade au crépuscule'), findsOneWidget);
        expect(find.text('Concoret · juillet à octobre'), findsOneWidget);
        expect(find.text('À l\'écoute du brame du cerf'), findsOneWidget, reason: 'paid on the spot in 2026, kept as an example');
        expect(find.text('Forêt de Brocéliande · septembre et octobre'), findsOneWidget);
        expect(find.text('25\u00a0€'), findsWidgets);
        expect(find.textContaining('sur place'), findsNothing);
        expect(find.image(const AssetImage('assets/images/univers/champignons.jpg')), findsOneWidget);
        expect(find.image(const AssetImage('assets/images/univers/foret.jpg')), findsOneWidget);
      });
    });
  }

  testWidgets('« Quelques balades au programme » is left out without payable balades upcoming', (tester) async {
    await _onPage(tester, [_priced(1, 'Balade sans paiement', inDays: 3, adult: 5, payment: false)], () async {
      expect(find.text('Quelques balades au programme'), findsNothing);
      expect(find.text('Ce que le bon leur ouvre'), findsOneWidget);
    });
  });

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the sections follow the order of the page $name', (tester) async {
      await _onPage(size: size, tester, _season(), () async {
        double top(String text) => tester.getTopLeft(find.text(text, skipOffstage: false)).dy;
        final order = [
          'Composez votre bon cadeau',
          'Quand pourront-ils l\'utiliser ?',
          'Quelques balades au programme',
          'Ce que le bon leur ouvre',
          'Comment ça marche ?',
          'Questions fréquentes',
          'Consultez son solde',
        ].map(top).toList();
        expect(order, orderedEquals([...order]..sort()));
      });
    });
  }

  testWidgets('the frise is on a line on desktop', (tester) async {
    await _onPage(tester, [], () async {
      final tops = {for (final step in _steps) tester.getTopLeft(find.text(step)).dy};
      expect(tops, hasLength(1));
    });
  });

  testWidgets('on a 390 px phone, the frise goes in a column and the univers and ideas hold', (tester) async {
    await _onPage(size: phone, tester, [], () async {
      final steps = [for (final step in _steps) tester.getTopLeft(find.text(step))];
      expect({for (final step in steps) step.dx}, hasLength(1), reason: 'aligned in a column');
      expect([for (final step in steps) step.dy], orderedEquals([for (final step in steps) step.dy]..sort()));
      expect(find.text('Avec 40\u00a0€, par exemple (tarifs 2026)'), findsOneWidget);
      for (final univers in ['Champignons et cueillette', 'Balades gourmandes']) {
        await tester.ensureVisible(find.text(univers));
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
      }
    });
  });

  testWidgets('the FAQ tells when the balades are announced', (tester) async {
    await _onPage(tester, [], () async {
      await _tap(tester, find.text('Quand les balades sont-elles annoncées ?'));
      expect(find.text('Au fil de l\'année, au moins un mois avant leur date. Le bon est valable 12 mois : il couvre une saison entière.'), findsOneWidget);
    });
  });

  group('the line under the amounts and the ideas under the preview', () {
    testWidgets('out of season, tell what the amount offered in 2026, and follow the amount', (tester) async {
      await _onPage(tester, [], () async {
        expect(
          find.text(
            'En 2026, 40\u00a0€ offrait par exemple 2 places adultes à « Entre chien et loup » (20\u00a0€), '
            '1 place adulte à « Randonnée naturaliste en forêt de Rennes » (40\u00a0€), '
            '4 places adultes à « L\'opéra des oiseaux aux Gayeulles » (10\u00a0€). '
            'Le programme 2027 sera différent, avec des tarifs du même ordre.',
          ),
          findsOneWidget,
        );
        expect(find.text('Avec 40\u00a0€, par exemple (tarifs 2026)'), findsOneWidget);
        expect(_idea('Entre chien et loup', '2 places adultes à 20\u00a0€'), findsOneWidget);
        expect(_idea('Randonnée naturaliste en forêt de Rennes', '1 place adulte à 40\u00a0€'), findsOneWidget);
        expect(find.image(const AssetImage('assets/images/exemples/62.jpg')), findsOneWidget);

        await _tap(tester, _amount('20\u00a0€'));
        expect(find.textContaining('En 2026, 20\u00a0€ offrait par exemple 1 place adulte à « Entre chien et loup » (20\u00a0€), 2 places adultes'), findsOneWidget);
        expect(find.text('Avec 20\u00a0€, par exemple (tarifs 2026)'), findsOneWidget);
        expect(_idea('Entre chien et loup', '1 place adulte à 20\u00a0€'), findsOneWidget);
        expect(_idea('L\'opéra des oiseaux aux Gayeulles', '2 places adultes à 10\u00a0€'), findsOneWidget);
        expect(find.text('Avec 40\u00a0€, par exemple (tarifs 2026)'), findsNothing);
      });
    });

    testWidgets('with fewer than 3 payable balades upcoming, still tell the 2026 tariffs', (tester) async {
      await _onPage(tester, _season().take(2).toList(), () async {
        expect(find.textContaining('En 2026, 40\u00a0€ offrait par exemple'), findsOneWidget);
        expect(find.text('Avec 40\u00a0€, par exemple (tarifs 2026)'), findsOneWidget);
      });
    });

    testWidgets('with 3 payable balades upcoming, tell what the amount offers on them', (tester) async {
      await _onPage(tester, _season(), () async {
        expect(find.textContaining('Avec 40\u00a0€, de quoi offrir un duo (2 adultes) sur'), findsOneWidget);
        expect(find.textContaining('En 2026, '), findsNothing);
        expect(find.text('Avec 40\u00a0€, par exemple'), findsOneWidget);
        expect(_idea('Sortie champignons', '3 places adultes à 12\u00a0€'), findsOneWidget);
        expect(_idea('Oiseaux du canal', '2 places adultes à 15\u00a0€'), findsOneWidget);
        expect(find.text('Nuit des chouettes', skipOffstage: false), findsOneWidget, reason: 'only in the programme');
      });
    });

    testWidgets('a free balade upcoming is left out of the line, the ideas and the programme', (tester) async {
      await _onPage(tester, [..._season(), _priced(4, 'Balade gratuite', inDays: 4, adult: 0)], () async {
        expect(find.textContaining('Avec 40\u00a0€, de quoi offrir un duo (2 adultes) sur 2 des 3 balades au programme.'), findsOneWidget);
        expect(_idea('Sortie champignons', '3 places adultes à 12\u00a0€'), findsOneWidget);
        expect(_idea('Oiseaux du canal', '2 places adultes à 15\u00a0€'), findsOneWidget);
        expect(find.text('Balade gratuite', skipOffstage: false), findsNothing);
      });
    });

    testWidgets('with 2 priced balades and a free one upcoming, still tell the 2026 tariffs', (tester) async {
      await _onPage(tester, [..._season().take(2), _priced(4, 'Balade gratuite', inDays: 4, adult: 0)], () async {
        expect(find.textContaining('En 2026, 40\u00a0€ offrait par exemple'), findsOneWidget);
        expect(find.text('Avec 40\u00a0€, par exemple (tarifs 2026)'), findsOneWidget);
      });
    });

    testWidgets('coming from a balade, the line names it even with fewer than 3 payable balades upcoming', (tester) async {
      await _onPage(location: '/bon-cadeau?montant=25&balade=3', tester, [_season().last], () async {
        expect(find.textContaining('Avec 25\u00a0€, de quoi offrir une place adulte sur Nuit des chouettes.'), findsOneWidget);
        expect(find.textContaining('En 2026, '), findsNothing);
        expect(find.text('Avec 25\u00a0€, par exemple (tarifs 2026)'), findsOneWidget);
        expect(_idea('À l\'écoute du brame du cerf', '1 place adulte à 25\u00a0€'), findsOneWidget);
      });
    });
  });
}
