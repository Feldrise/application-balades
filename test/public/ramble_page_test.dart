import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/themes/valeurs.dart';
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

      for (final (what, ramble, pose) in [
        ('with a photo, a character looks at it', () => _champignons(7, inDays: 20).copyWith(coverImage: 'foret.webp'), Pose.loupe),
        ('without a photo, a character points at the title', () => _champignons(7, inDays: 20), Pose.dos),
        ('a cancelled balade has no character', () => _champignons(7, inDays: 20, cancelled: true), null),
      ]) {
        testWidgets(what, (tester) async {
          await _onPage(tester, size, '/balades/7', () => [ramble()], (api) async {
            expect([for (final character in tester.widgetList<Character>(find.byType(Character))) character.pose], [?pose]);
          });
        });
      }

      testWidgets('its ticket is for the date of the page, and the other dates of the balade open theirs', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          expect(find.descendant(of: find.byType(Ticket), matching: find.text('Samedi 19 décembre')), findsOneWidget);
          expect(find.text('Aussi le'), findsOneWidget);
          expect(find.text('lundi 21 décembre à 10h'), findsOneWidget);
          expect(find.text('mercredi 23 décembre à 10h, complet'), findsOneWidget);
          expect(find.textContaining('dimanche 20 décembre'), findsNothing, reason: 'another title is another balade');

          await _tap(tester, find.text('lundi 21 décembre à 10h'));
          expect(currentLocation(tester), '/balades/8');
          expect(find.descendant(of: find.byType(Ticket), matching: find.text('Lundi 21 décembre')), findsOneWidget);
        });
      });

      testWidgets('the price of the oval, « dès 6 € », is written again in ink on the ticket', (tester) async {
        final semantics = tester.ensureSemantics();
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          expect(find.bySemanticsLabel('dès 6\u00a0€'), findsOneWidget);
          final inked = find.byElementPredicate((element) {
            final widget = element.widget;
            return widget is Text &&
                widget.data == '6\u00a0€' &&
                widget.style?.color == Valeurs.couleurEncre &&
                element.findAncestorWidgetOfExactType<Ticket>() != null;
          });
          expect(inked, findsOneWidget);
        });
        semantics.dispose();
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
        });
      });

      testWidgets('goes back to the catalogue', (tester) async {
        await _onPage(tester, size, '/balades/7', _sortie, (api) async {
          await _tap(tester, find.text('Toutes les balades'));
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

  testWidgets('beside the ticket, the 5 other dates around the one of the page, and « Voir les N dates » all of them', (tester) async {
    await _onPage(tester, desktop, '/balades/20', () => [for (var i = 0; i < 9; i++) _champignons(20 + i, inDays: 20 + i)], (api) async {
      expect(find.text('dimanche 20 décembre à 10h'), findsOneWidget);
      expect(find.text('jeudi 24 décembre à 10h'), findsOneWidget);
      expect(find.text('vendredi 25 décembre à 10h'), findsNothing);

      await _tap(tester, find.text('Voir les 9 dates'));
      expect(find.text('dimanche 27 décembre à 10h'), findsOneWidget);
    });
  });

  for (final (name, size) in [('on a phone', phone), ('on desktop', desktop)]) {
    testWidgets('without a photo, no room is kept for it $name', (tester) async {
      await _onPage(tester, size, '/balades/7', _sortie, (api) async {
        expect(find.byType(RambleCover), findsNothing);
      });
    });

    testWidgets('with a photo, it shows large $name', (tester) async {
      await _onPage(tester, size, '/balades/7', () => [_champignons(7, inDays: 20).copyWith(coverImage: 'foret.webp')], (api) async {
        expect(find.byType(RambleCover), findsOneWidget);
      });
    });
  }

  testWidgets('a cancelled balade still tells its tariffs and its places', (tester) async {
    await _onPage(tester, phone, '/balades/7', () => [_champignons(7, inDays: 20, placesLeft: 3, cancelled: true)], (api) async {
      expect(find.text('Balade annulée'), findsOneWidget);
      expect(find.text('3 places restantes'), findsOneWidget, reason: 'told, never as an incentive');
      expect(find.text('12\u00a0€'), findsOneWidget);
      expect(find.text('Enfant'), findsOneWidget);
      expect(find.byType(CallToActionButton), findsNothing);
    });
  });

  testWidgets('the other dates are in ink, their line alone in green, and in white on a green card', (tester) async {
    await _onPage(tester, phone, '/balades/7', _sortie, (api) async {
      final style = tester.widget<Text>(find.text('lundi 21 décembre à 10h')).style!;
      expect(style.color, Valeurs.couleurEncre);
      expect(style.decorationColor, Valeurs.couleurVert);
    });
    await _onPage(tester, phone, '/balades', _sortie, (api) async {
      final style = tester.widget<Text>(find.text('lundi 21 décembre')).style!;
      expect(style.color, Valeurs.couleurSurface);
      expect(style.decorationColor, Valeurs.couleurSurface);
    });
  });
}
