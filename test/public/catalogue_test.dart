import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/dashed_shape.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../support/fonts.dart';
import 'public_app.dart';

/// Sunday 29 November 2026: in 20 days, Saturday 19 December; in 40 days, Friday 8 January.
final _today = DateTime(2026, 11, 29, 8);

Ramble _champignons(int id, {required int inDays, int? placesLeft = 8}) =>
    balade(id, inDays: inDays, title: 'Sortie champignons', placesLeft: placesLeft).copyWith(
      estimatedDuration: const Duration(hours: 2),
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant', amount: 6),
      ],
    );

Ramble _gayeulles(int id, {required int inDays}) =>
    balade(id, inDays: inDays, title: 'Balade des Gayeulles', guides: [val], location: 'Parc des Gayeulles', zone: 'rennes');

/// Runs [body] on the catalogue, on [today], with the balades of the API made by [makeApi].
Future<void> _onCatalogue(WidgetTester tester, Size size, FakeApi Function() makeApi, Future<void> Function(FakeApi api) body) =>
    withClock(Clock.fixed(_today), () async {
      final api = makeApi();
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/balades', size: size);
        await body(api);
        expectNoOverflow(tester);
      });
    });

/// On a phone, unfolds the filters behind « Choisir un lieu, une date, un guide »; on desktop, they always show.
Future<void> _openFilters(WidgetTester tester) async {
  final toggle = find.text('Choisir un lieu, une date, un guide');
  if (toggle.evaluate().isNotEmpty) await _tap(tester, toggle);
}

/// Brings [finder] into view, then taps it.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The day of the calendar whose accessible label starts with [day], e.g. « samedi 19 décembre ».
Finder _day(String day) => find.bySemanticsLabel(RegExp('^$day'));

/// The query parameters of the last balades list asked to the API.
Map<String, String> _lastListQuery(FakeApi api) => api.requests.lastWhere((r) => r.method == 'GET' && r.url.path.endsWith('/rambles')).url.queryParameters;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('on a phone, the filters are folded so that the first balade shows without scrolling', (tester) async {
    await _onCatalogue(tester, phone, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 21)]), (api) async {
      expect(find.byTooltip('Mois suivant'), findsNothing);
      expect(find.text('Rechercher une balade'), findsNothing);
      expect(tester.getTopLeft(find.text('Sortie champignons')).dy, lessThan(phone.height));

      await _tap(tester, find.text('Choisir un lieu, une date, un guide'));
      expect(find.text('Décembre 2026'), findsOneWidget);
      expect(find.byTooltip('Mois suivant'), findsOneWidget);

      await _tap(tester, find.text('Rennes'));
      await _tap(tester, find.text('Vos choix : Rennes'));
      expect(find.byTooltip('Mois suivant'), findsNothing);
      expect(find.text('Vos choix : Rennes'), findsOneWidget, reason: 'folded, the choices still show');
    });
  });

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    group('the catalogue $name', () {
      testWidgets('opens on the month of the next balade, under the title of the programme', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 40)]), (api) async {
          await _openFilters(tester);
          expect(find.text('Le programme des balades'), findsOneWidget);
          expect(find.text('Décembre 2026'), findsOneWidget);
          expect(find.text('Tout décembre'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsOneWidget);
          expect(find.text('Balade des Gayeulles'), findsNothing);
        });
      });

      testWidgets('the arrows go to the next month and back', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 40)]), (api) async {
          await _openFilters(tester);
          await _tap(tester, find.byTooltip('Mois suivant'));
          expect(find.text('Janvier 2027'), findsOneWidget);
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsNothing);

          await _tap(tester, find.byTooltip('Mois précédent'));
          expect(find.text('Décembre 2026'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsOneWidget);
        });
      });

      testWidgets('touching a day shows its balades only, and « Tout le mois » the whole month again', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 23)]), (api) async {
          await _openFilters(tester);
          await _tap(tester, _day('samedi 19 décembre'));
          expect(find.text('Samedi 19 décembre'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsOneWidget);
          expect(find.text('Balade des Gayeulles'), findsNothing);

          await _tap(tester, find.text('Tout le mois'));
          expect(find.text('Tout décembre'), findsOneWidget);
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
        });
      });

      testWidgets('a day with a full balade says so, and past days cannot be touched', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20, placesLeft: 0), _champignons(3, inDays: -1)]), (api) async {
          await _openFilters(tester);
          await _tap(tester, find.byTooltip('Mois précédent'));
          expect(find.text('Novembre 2026'), findsOneWidget);
          expect(_day('samedi 28 novembre'), findsNothing, reason: 'a past day is greyed, without its balades');

          await _tap(tester, find.byTooltip('Mois suivant'));
          expect(_day('samedi 19 décembre, 1 balade, complète'), findsOneWidget);
        });
      });

      testWidgets('a day where everything is full is outlined in dashes, and their meaning is written', (tester) async {
        await _onCatalogue(
          tester,
          size,
          () => FakeApi(rambles: [_champignons(1, inDays: 20), _champignons(2, inDays: 20, placesLeft: 0), _champignons(3, inDays: 21, placesLeft: 0)]),
          (api) async {
            await _openFilters(tester);
            Finder dashed(String day) =>
                find.descendant(of: _day(day), matching: find.byWidgetPredicate((w) => w is Material && w.shape is DashedRectangleBorder));
            expect(dashed('samedi 19 décembre, 2 balades, 1 complète'), findsNothing, reason: 'one still has places');
            expect(dashed('dimanche 20 décembre, 1 balade, complète'), findsOneWidget);
            expect(find.text('En tirets : complet, avec liste d\'attente.'), findsOneWidget);
          },
        );
      });

      testWidgets('the zone filter asks the API for the balades of the zone', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 21)]), (api) async {
          await _openFilters(tester);
          expect(_lastListQuery(api).containsKey('zone'), isFalse);

          await _tap(tester, find.text('Rennes'));
          expect(_lastListQuery(api)['zone'], 'rennes');
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsNothing);

          await _tap(tester, find.text('Brocéliande').first);
          expect(_lastListQuery(api)['zone'], 'broceliande');
          expect(find.text('Sortie champignons'), findsOneWidget);
          expect(find.text('Balade des Gayeulles'), findsNothing);

          await _tap(tester, find.text('Brocéliande').first);
          expect(_lastListQuery(api).containsKey('zone'), isFalse);
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
        });
      });

      testWidgets('the guide filter shows the balades with the guide', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 21)]), (api) async {
          await _openFilters(tester);
          await _tap(tester, find.text('Val Morin').first);
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsNothing);
        });
      });

      testWidgets('the search finds a balade by a word of its title', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 21)]), (api) async {
          await _openFilters(tester);
          await tester.enterText(find.byType(TextField).first, 'gayeulles');
          await tester.pumpAndSettle();
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsNothing);
        });
      });

      testWidgets('a row shows the date, the time, the place, the guide and the starting price, and opens the balade page', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(7, inDays: 20)]), (api) async {
          final row = find.byType(ProgrammeRow);
          for (final text in ['samedi', '19', 'décembre', '10h, pendant 2h', 'dès 6\u00a0€']) {
            expect(
              find.descendant(of: row, matching: find.text(text)),
              findsOneWidget,
              reason: text,
            );
          }
          expect(find.descendant(of: row, matching: find.textContaining('avec Vera Lemoine')), findsOneWidget);
          expect(
            find.descendant(of: row, matching: find.byType(PriceOval)),
            findsNothing,
            reason: 'the oval is for the ticket',
          );

          await _tap(tester, find.text('Sortie champignons'));
          expect(currentLocation(tester), '/balades/7');
        });
      });

      testWidgets('the dates of one title share a row, « Aussi » opening the first three of them', (tester) async {
        await _onCatalogue(
          tester,
          size,
          () => FakeApi(
            rambles: [
              for (final (i, inDays) in [20, 22, 24, 26, 27].indexed) _champignons(i + 1, inDays: inDays),
              balade(6, inDays: 21, title: 'Sortie champignon'),
            ],
          ),
          (api) async {
            expect(find.text('Sortie champignons'), findsOneWidget);
            expect(find.text('Sortie champignon'), findsOneWidget, reason: 'a title differing by one character is another balade');
            expect(find.text('Aussi'), findsOneWidget);
            expect(find.text('dimanche 20 décembre'), findsNothing, reason: 'the other balade is not a date of this one');
            expect(find.text('et une autre date'), findsOneWidget);

            await _tap(tester, find.text('mercredi 23 décembre'));
            expect(currentLocation(tester), '/balades/3');
          },
        );
      });

      testWidgets('« Aussi » tells apart two dates of the same day by their time', (tester) async {
        Ramble at(int id, int inDays, int hour) {
          final date = _champignons(id, inDays: inDays).date!;
          return _champignons(id, inDays: inDays).copyWith(date: DateTime(date.year, date.month, date.day, hour));
        }

        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), at(2, 23, 16), at(3, 23, 18)]), (api) async {
          expect(find.text('mardi 22 décembre'), findsNothing, reason: 'two dates of one day read the same');
          expect(find.text('mardi 22 décembre à 16h'), findsOneWidget);

          await _tap(tester, find.text('mardi 22 décembre à 18h'));
          expect(currentLocation(tester), '/balades/3');
        });
      });

      testWidgets('the places are told in words, with urgency only from 3 places down', (tester) async {
        await _onCatalogue(
          tester,
          size,
          () => FakeApi(
            rambles: [
              balade(1, inDays: 20, title: 'Huit places', placesLeft: 8),
              balade(2, inDays: 21, title: 'Trois places', placesLeft: 3),
              balade(3, inDays: 22, title: 'Une place', placesLeft: 1),
              balade(4, inDays: 23, title: 'Complète', placesLeft: 0),
            ],
          ),
          (api) async {
            expect(find.text('8 places'), findsOneWidget);
            expect(find.text('Plus que 3 places'), findsOneWidget);
            expect(find.text('Plus qu\'une place'), findsOneWidget);
            expect(find.text('Complet, liste d\'attente'), findsOneWidget);
          },
        );
      });

      testWidgets('cancelled and past balades are left out', (tester) async {
        await _onCatalogue(
          tester,
          size,
          () => FakeApi(
            rambles: [
              _champignons(1, inDays: 20),
              balade(2, inDays: 21, title: 'Balade annulée', cancelled: true),
              balade(3, inDays: -1, title: 'Balade passée'),
            ],
          ),
          (api) async {
            await _openFilters(tester);
            await _tap(tester, find.byTooltip('Mois précédent'));
            expect(find.text('Balade passée'), findsNothing);
            await _tap(tester, find.byTooltip('Mois suivant'));
            expect(find.text('Sortie champignons'), findsOneWidget);
            expect(find.text('Balade annulée'), findsNothing);
          },
        );
      });

      testWidgets('the list ends on a link to the next month with its balades, which shows them', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20), _gayeulles(2, inDays: 40)]), (api) async {
          expect(find.text('Tout décembre'), findsOneWidget);
          await _tap(tester, find.text('Voir janvier, 1 balade'));
          expect(find.text('Tout janvier'), findsOneWidget);
          expect(find.text('Balade des Gayeulles'), findsOneWidget);
          expect(find.textContaining('février'), findsNothing, reason: 'the next month without balades has no link');
        });
      });

      testWidgets('the month before the current one cannot be shown', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20)]), (api) async {
          await _openFilters(tester);
          await _tap(tester, find.byTooltip('Mois précédent'));
          expect(find.text('Novembre 2026'), findsOneWidget);
          final previous = tester.widget<IconButton>(find.ancestor(of: find.byIcon(LucideIcons.chevronLeft), matching: find.byType(IconButton)));
          expect(previous.onPressed, isNull);
        });
      });

      testWidgets('with nothing to show, a scene and two ways out: the filters taken back, or a gift voucher', (tester) async {
        await _onCatalogue(tester, size, () => FakeApi(rambles: [_champignons(1, inDays: 20)]), (api) async {
          expect(find.byType(Scene), findsOneWidget);
          await _openFilters(tester);
          await _tap(tester, find.text('Rennes'));
          expect(find.text('Aucune balade ne correspond'), findsOneWidget);
          expect(find.text('0 balade'), findsOneWidget);
          expect(find.byType(Scene), findsOneWidget, reason: 'one scene per page: the one of the top gives way');

          await _tap(tester, find.text('Effacer les filtres'));
          expect(find.text('Sortie champignons'), findsOneWidget);

          await _tap(tester, find.text('Rennes'));
          await _tap(tester, find.text('Offrir une balade en bon cadeau'));
          expect(currentLocation(tester), '/bon-cadeau');
        });
      });
    });
  }

  testWidgets('on a phone, the list of the programme starts in the upper half of the screen', (tester) async {
    await loadAppFonts();
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades', size: phone);
      expect(tester.getTopLeft(find.byType(ProgrammeList)).dy, lessThan(500));
      expect(find.byType(Scene), findsOneWidget);
    });
  });
}
