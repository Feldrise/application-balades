import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import 'public_app.dart';

/// Sunday 29 November 2026: in 20 days, Saturday 19 December.
final _today = DateTime(2026, 11, 29, 8);

/// One of the guides the site presents, found by the identifier of her guide profile.
const _vera = Guide(2, firstName: 'Vera', lastName: 'Lorenzetti', email: 'vera@example.com', isActive: true);

Ramble _champignons(int id, {required int inDays, int? placesLeft = 8, bool paymentEnabled = true, bool cancelled = false}) =>
    balade(id, inDays: inDays, title: 'Sortie champignons', guides: [_vera], placesLeft: placesLeft, cancelled: cancelled).copyWith(
      description: 'Une matinée en forêt.',
      meetingPoint: 'Parking de l\'étang',
      equipmentNeeded: 'Bottes et panier',
      prerequisites: 'Dès 6 ans',
      estimatedDuration: const Duration(hours: 2),
      paymentEnabled: paymentEnabled,
      cancellationReason: cancelled ? 'Orage' : null,
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant', amount: 6),
      ],
    );

/// The balade 7 on Saturday 19 December, and its other dates: Monday 21 (8) and Wednesday 23, full (9).
List<Ramble> _sortie({bool paymentEnabled = true}) => [
  _champignons(7, inDays: 20, paymentEnabled: paymentEnabled),
  _champignons(8, inDays: 22, paymentEnabled: paymentEnabled),
  _champignons(9, inDays: 24, placesLeft: 0, paymentEnabled: paymentEnabled),
  balade(10, inDays: 21, title: 'Sortie champignon'),
];

/// Runs [body] on the page [location], on [today], with the balades made by [rambles].
Future<void> _onPage(WidgetTester tester, Size size, String location, List<Ramble> Function() rambles, Future<void> Function(FakeApi api) body) =>
    withClock(Clock.fixed(_today), () async {
      final api = FakeApi(rambles: rambles());
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: location, size: size);
        await body(api);
        expectNoOverflow(tester);
      });
    });

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _reserve(String label) => find.widgetWithText(CallToActionButton, label);

/// A date of the booking panel, by its accessible label, e.g. « Sam 19 déc ».
Finder _date(String day) => find.bySemanticsLabel(RegExp('^$day'));

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    group('the balade page $name', () {
      testWidgets('starts with the title, then when and where, and the guides by full name', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          expect(find.textContaining(RegExp(r'^Samedi 19 décembre à 10h, ')), findsOneWidget);
          expect(find.text('Sortie champignons'), findsOneWidget);
          expect(find.text('Avec Vera Lorenzetti'), findsOneWidget);
        });
      });

      testWidgets('lists every date of the balade, the one of the page selected, and opens the others', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          expect(find.text('Les dates'), findsOneWidget);
          expect(tester.getSemantics(_date('Sam 19 déc')), isSemantics(isSelected: true));
          expect(tester.getSemantics(_date('Lun 21 déc')), isSemantics(isSelected: false));
          expect(_date('Mer 23 déc, 10h, complet'), findsOneWidget);
          expect(_date('Dim 20 déc'), findsNothing, reason: 'another title is another balade');

          await _tap(tester, _date('Lun 21 déc'));
          expect(currentLocation(tester), '/balades/8');
          expect(tester.getSemantics(_date('Lun 21 déc')), isSemantics(isSelected: true));
        });
      });

      testWidgets('says when, where, the places left exactly and the tariffs, and books on its own page', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          for (final text in [
            'Samedi 19 décembre',
            '10h, pendant 2h',
            'Paimpont',
            '8 places restantes',
            'Adulte',
            '12\u00a0€',
            'Enfant',
            'Vous confirmez qui vient 3 jours avant la balade. Le paiement s\'ouvre à la confirmation et reste possible même après la balade.',
          ]) {
            expect(find.text(text), findsWidgets, reason: text);
          }

          await _tap(tester, _reserve('Réserver').first);
          expect(currentLocation(tester), '/balades/7/reserver');
          expect(find.text('Sortie champignons'), findsWidgets);
          expect(find.text('Combien êtes-vous\u00a0?'), findsOneWidget);
        });
      });

      testWidgets('a full balade offers its waiting list instead', (tester) async {
        await _onPage(tester, size, '/balades/9', _sortie, (api) async {
          expect(find.text('Complet, liste d\'attente'), findsOneWidget);
          expect(_reserve('Réserver'), findsNothing);
          await _tap(tester, _reserve('Liste d\'attente').first);
          expect(currentLocation(tester), '/balades/9/reserver');
        });
      });

      testWidgets('with online payment, a gift voucher is accepted and the balade can be offered at its adult tariff', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          expect(find.text('Bon cadeau accepté'), findsOneWidget);
          await _tap(tester, find.text('Offrir cette balade en bon cadeau'));
          expect(currentLocation(tester), '/bon-cadeau?montant=12&balade=7');
        });
      });

      testWidgets('without online payment, a gift voucher is not accepted and the balade cannot be offered', (tester) async {
        await _onPage(tester, size, '/balades/7', () => _sortie(paymentEnabled: false), (api) async {
          expect(find.text('Bon cadeau non accepté sur cette balade'), findsOneWidget);
          expect(find.text('Offrir cette balade en bon cadeau'), findsNothing);
          expect(find.text('Vous confirmez qui vient 3 jours avant la balade. Rien à payer en ligne.'), findsOneWidget);
          expect(find.textContaining('Le paiement'), findsNothing, reason: 'no payment is promised without online payment');
        });
      });

      testWidgets('within 3 days of the balade, says the reservation is confirmed right away', (tester) async {
        await _onPage(tester, size, '/balades/11', () => [_champignons(11, inDays: 2, paymentEnabled: true)], (api) async {
          expect(
            find.text(
              'La balade a lieu dans moins de 3\u00a0jours\u00a0: s\'il reste assez de places, la réservation est confirmée tout de suite. '
              'Le paiement s\'ouvre à la confirmation et reste possible même après la balade.',
            ),
            findsOneWidget,
          );
          expect(find.textContaining('3 jours avant'), findsNothing);
        });
      });

      testWidgets('within 3 days of a full balade, promises no confirmation', (tester) async {
        await _onPage(tester, size, '/balades/12', () => [_champignons(12, inDays: 2, placesLeft: 0)], (api) async {
          expect(find.textContaining('confirmée tout de suite'), findsNothing);
          expect(find.text('Complet, liste d\'attente'), findsOneWidget);
        });
      });

      testWidgets('then tells about the balade, the practical information and the guide', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          for (final text in [
            'La balade',
            'Une matinée en forêt.',
            'Infos pratiques',
            'Rendez-vous',
            'À prévoir',
            'Bottes et panier',
            'Bon à savoir',
            'Dès 6 ans',
            'Votre guide',
            'Vera Lorenzetti',
          ]) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(find.textContaining('Parking de l\'étang'), findsOneWidget, reason: 'the meeting point, with the place');
          expect(find.textContaining('Société Mycologique de Rennes'), findsOneWidget, reason: 'the presentation written in the app');
          expect(find.text('Pour offrir\u00a0?'), size == phone ? findsOneWidget : findsNothing);
        });
      });

      testWidgets('goes back to the catalogue', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          await _tap(tester, size == phone ? find.byTooltip('Toutes les balades') : find.text('Toutes les balades'));
          expect(currentLocation(tester), '/balades');
        });
      });

      testWidgets('a cancelled balade says so, without booking', (tester) async {
        await _onPage(tester, size, '/balades/7', () => [_champignons(7, inDays: 20, cancelled: true)], (api) async {
          expect(find.text('Balade annulée'), findsOneWidget);
          expect(find.textContaining('Orage'), findsOneWidget);
          expect(_reserve('Réserver'), findsNothing);
          expect(_reserve('Liste d\'attente'), findsNothing);
        });
      });
    });
  }

  testWidgets('on a phone, the booking bar shows only once the booking panel has left the screen', (tester) async {
    await _onPage(tester, phone, '/balades/7', _sortie, (api) async {
      expect(_reserve('Réserver'), findsOneWidget, reason: 'the button of the panel only');

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(_reserve('Réserver'), findsNWidgets(2));
      final bar = _reserve('Réserver').hitTestable();
      expect(bar, findsOneWidget);
      expect(tester.getBottomLeft(bar).dy, greaterThan(phone.height - 100));
      expect(find.text('Sam 19 déc à 10h, 8 places restantes'), findsOneWidget);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, 4000));
      await tester.pumpAndSettle();
      expect(_reserve('Réserver'), findsOneWidget);
    });
  });

  testWidgets('on desktop, the booking panel stays on the right while reading', (tester) async {
    await _onPage(tester, desktop, '/balades/7', _sortie, (api) async {
      final reserve = _reserve('Réserver');
      expect(tester.getCenter(reserve).dx, greaterThan(desktop.width / 2));

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pumpAndSettle();

      expect(reserve.hitTestable(), findsOneWidget);
      expect(tester.getRect(reserve).top, greaterThan(0));
      expect(tester.getRect(reserve).bottom, lessThan(desktop.height));
    });
  });

  testWidgets('on desktop, the panel shows 6 dates around the one of the page, and « Voir les N dates » the others', (tester) async {
    await _onPage(tester, desktop, '/balades/20', () => [for (var i = 0; i < 9; i++) _champignons(20 + i, inDays: 20 + i)], (api) async {
      expect(_date('Sam 19 déc'), findsOneWidget);
      expect(_date('Jeu 24 déc'), findsOneWidget);
      expect(_date('Ven 25 déc'), findsNothing);

      await _tap(tester, find.text('Voir les 9 dates'));
      expect(_date('Dim 27 déc'), findsOneWidget);
    });
  });
}
