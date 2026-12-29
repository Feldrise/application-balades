import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/home/home_page.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../management/management_app.dart';
import 'public_app.dart';

/// Sunday 29 November 2026.
final _today = DateTime(2026, 11, 29, 8);

/// The three guides presented by the site, with the identifiers of their profiles in the API.
const _vera = Guide(2, firstName: 'Vera', lastName: 'Lorenzetti', email: 'vera@example.com', isActive: true);
const _valentin = Guide(5, firstName: 'Valentin', lastName: 'Legendre', email: 'valentin@example.com', isActive: true);
const _val = Guide(6, firstName: 'Val', lastName: 'Fortina', email: 'val@example.com', isActive: true);

Ramble _priced(Ramble ramble) => ramble.copyWith(
  prices: const [
    RamblePrice(label: 'Adulte', amount: 12),
    RamblePrice(label: 'Enfant', amount: 6),
  ],
);

/// Runs [body] on the home page, on [today], with [rambles] served by the API (made in the fixed clock).
Future<void> _onHome(WidgetTester tester, Size size, List<Ramble> Function() rambles, Future<void> Function(FakeApi api) body) =>
    withClock(Clock.fixed(_today), () async {
      final api = FakeApi(rambles: rambles());
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/', size: size);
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

/// Answers the programme with an error until told otherwise.
class _FailingApi extends FakeApi {
  _FailingApi(List<Ramble> rambles) : super(rambles: rambles);

  bool fails = true;

  @override
  Future<http.Response> handle(http.Request request) async => fails && request.url.path.endsWith('/rambles') ? http.Response('{}', 500) : super.handle(request);
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    group('the home page $name', () {
      testWidgets('shows the next four balades of the API, soonest first, and the soonest opens its page', (tester) async {
        await _onHome(
          tester,
          size,
          () => [
            _priced(balade(5, inDays: 20, title: 'Les lichens')),
            _priced(balade(1, inDays: 3, title: 'Champignons de Paimpont')),
            _priced(balade(2, inDays: 5, title: 'Oiseaux du canal')),
            _priced(balade(3, inDays: 8, title: 'Plantes sauvages')),
            _priced(balade(4, inDays: 12, title: 'Arbres remarquables')),
            _priced(balade(6, inDays: -2, title: 'Balade passée')),
          ],
          (api) async {
            expect(find.text('Les prochaines balades'), findsOneWidget);
            for (final title in ['Champignons de Paimpont', 'Oiseaux du canal', 'Plantes sauvages', 'Arbres remarquables']) {
              expect(find.text(title), findsOneWidget, reason: title);
            }
            expect(find.text('Les lichens'), findsNothing);
            expect(find.text('Balade passée'), findsNothing);

            await _tap(tester, find.text('Champignons de Paimpont'));
            expect(currentLocation(tester), '/balades/1');
          },
        );
      });

      testWidgets('« Tout le programme » leads to the catalogue', (tester) async {
        await _onHome(tester, size, () => [_priced(balade(1, inDays: 3))], (api) async {
          await _tap(tester, find.text('Tout le programme'));
          expect(currentLocation(tester), '/balades');
        });
      });

      testWidgets('each presented guide shows its own next balade, found by its identifier, even full, which opens its page', (tester) async {
        await _onHome(
          tester,
          size,
          () => [
            _priced(balade(1, inDays: 3, title: 'Oiseaux du canal', guides: [_valentin])),
            _priced(balade(2, inDays: 4, title: 'Champignons complets', guides: [_vera], placesLeft: 0)),
            _priced(balade(3, inDays: 6, title: 'Plantes et champignons', guides: [_val, _vera])),
            _priced(balade(4, inDays: 9, title: 'Usages des plantes', guides: [_val])),
            _priced(balade(5, inDays: 12, title: 'Oiseaux d\'hiver', guides: [_valentin])),
          ],
          (api) async {
            for (final guide in ['Vera Lorenzetti', 'Valentin Legendre', 'Val Fortina']) {
              expect(find.text(guide), findsOneWidget, reason: guide);
            }
            expect(
              find.bySemanticsLabel(RegExp(r"^Sa prochaine balade, avec Vera Lorenzetti : Champignons complets, .*complète, liste d'attente")),
              findsOneWidget,
              reason: 'a full balade still is the next one: its waiting list is open',
            );
            expect(find.bySemanticsLabel(RegExp(r'^Sa prochaine balade, avec Valentin Legendre : Oiseaux du canal, ')), findsOneWidget);
            expect(find.bySemanticsLabel(RegExp(r'^Sa prochaine balade, avec Val Fortina : Plantes et champignons, ')), findsOneWidget);

            await _tap(tester, find.bySemanticsLabel(RegExp(r'^Sa prochaine balade, avec Valentin Legendre')));
            expect(currentLocation(tester), '/balades/1');
          },
        );
      });

      testWidgets('tells the essentials in one line, and offers the gift voucher', (tester) async {
        await _onHome(tester, size, () => [], (api) async {
          expect(find.textContaining(RegExp(r'dès\s6\sans'), findRichText: true), findsOneWidget);
          expect(find.text('Offrez une balade, ils choisiront la date', findRichText: true), findsOneWidget);

          await _tap(tester, find.descendant(of: find.byType(HomePage), matching: find.widgetWithText(OutlinedButton, 'Offrir un bon cadeau')));
          expect(currentLocation(tester), '/bon-cadeau');
        });
      });
    });
  }

  testWidgets('without the programme, the home page tells the failure, keeps its other parts, and « Réessayer » loads it again', (tester) async {
    await withClock(Clock.fixed(_today), () async {
      final api = _FailingApi([_priced(balade(1, inDays: 3, title: 'Champignons de Paimpont'))]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/', size: phone);
        expect(find.text('Le programme n\'a pas pu être chargé'), findsOneWidget);
        expect(find.textContaining('Trois guides'), findsOneWidget);
        expect(find.textContaining('Pas de date au programme'), findsNothing, reason: 'nobody knows, the programme did not load');

        api.fails = false;
        await _tap(tester, find.widgetWithText(OutlinedButton, 'Réessayer'));
        expect(find.text('Champignons de Paimpont'), findsOneWidget);
        expect(find.text('Le programme n\'a pas pu être chargé'), findsNothing);
      });
    });
  });
}
