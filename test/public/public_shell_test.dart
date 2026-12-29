import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import 'public_app.dart';

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    group('the public shell $name', () {
      testWidgets('the root is a home page, not a redirection to the catalogue', (tester) async {
        final api = FakeApi(rambles: [balade(1, inDays: 10)]);
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: '/', size: size);

          expect(currentLocation(tester), '/');
          expect(find.text('Voir les balades'), findsOneWidget);
          expectNoOverflow(tester);
        });
      });

      for (final gone in ['/mon-compte', '/aide']) {
        testWidgets('$gone no longer exists', (tester) async {
          final api = FakeApi();
          await withFakeApi(api, () async {
            await pumpPublicApp(tester, api: api, location: gone, size: size);

            expect(find.text('Cette page est introuvable'), findsOneWidget);
            expect(find.textContaining('À venir'), findsNothing);
            await tester.tap(find.widgetWithText(CallToActionButton, 'Voir les balades'));
            await tester.pumpAndSettle();
            expect(currentLocation(tester), '/balades');
            expectNoOverflow(tester);
          });
        });
      }
    });
  }

  group('on desktop, the top bar', () {
    for (final (label, route) in [('Balades', '/balades'), ('Mes réservations', '/mes-reservations'), ('Offrir un bon cadeau', '/bon-cadeau')]) {
      testWidgets('« $label » leads to $route and marks it', (tester) async {
        final api = FakeApi(rambles: [balade(1, inDays: 10)]);
        final semantics = tester.ensureSemantics();
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: '/', size: desktop);

          await tester.tap(find.descendant(of: _topBar, matching: find.text(label)));
          await tester.pumpAndSettle();

          expect(currentLocation(tester), route);
          if (route != '/bon-cadeau') {
            expect(tester.getSemantics(find.descendant(of: _topBar, matching: find.text(label))), isSemantics(label: label, isSelected: true));
          }
          expectNoOverflow(tester);
        });
        semantics.dispose();
      });
    }

    testWidgets('the logo leads home', (tester) async {
      final api = FakeApi(rambles: [balade(1, inDays: 10)]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/balades', size: desktop);

        await tester.tap(find.descendant(of: _topBar, matching: find.byTooltip('Accueil')));
        await tester.pumpAndSettle();

        expect(currentLocation(tester), '/');
      });
    });

    testWidgets('has no burger', (tester) async {
      final api = FakeApi(rambles: [balade(1, inDays: 10)]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/', size: desktop);
        expect(find.byTooltip('Menu'), findsNothing);
      });
    });
  });

  group('on a phone, the burger', () {
    testWidgets('opens the menu under the bar, without the desktop links', (tester) async {
      final api = FakeApi(rambles: [balade(1, inDays: 10)]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/', size: phone);
        expect(find.descendant(of: _topBar, matching: find.text('Balades')), findsNothing);

        await tester.tap(find.byTooltip('Menu'));
        await tester.pumpAndSettle();

        for (final entry in [
          'Accueil',
          'Les balades',
          'Mes réservations',
          'Offrir un bon cadeau',
          'Vous êtes guide ? Espace guide',
          'Se connecter',
          'contact@baladeecologique.com',
        ]) {
          expect(
            find.descendant(of: _menu, matching: find.text(entry)),
            findsOneWidget,
            reason: entry,
          );
        }
        expectNoOverflow(tester);
      });
    });

    for (final (how, close) in <(String, Future<void> Function(WidgetTester))>[
      ('a second touch', (tester) => tester.tap(find.byTooltip('Menu'))),
      ('Escape', (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape)),
      ('a touch beside it', (tester) => tester.tapAt(Offset(phone.width / 2, phone.height - 10))),
    ]) {
      testWidgets('closes the menu with $how, saying each time whether it is open', (tester) async {
        final api = FakeApi(rambles: [balade(1, inDays: 10)]);
        final semantics = tester.ensureSemantics();
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: '/', size: phone);
          expect(tester.getSemantics(find.byTooltip('Menu')), isSemantics(isExpanded: false));

          await tester.tap(find.byTooltip('Menu'));
          await tester.pumpAndSettle();
          expect(_menu, findsOneWidget);
          expect(tester.getSemantics(find.byTooltip('Menu')), isSemantics(isExpanded: true));

          await close(tester);
          await tester.pumpAndSettle();
          expect(_menu, findsNothing);
          expect(currentLocation(tester), '/');
        });
        semantics.dispose();
      });
    }

    for (final (entry, route) in [
      ('Les balades', '/balades'),
      ('Mes réservations', '/mes-reservations'),
      ('Offrir un bon cadeau', '/bon-cadeau'),
      ('Se connecter', '/connexion'),
      ('Accueil', '/'),
    ]) {
      testWidgets('menu entry « $entry » leads to $route and closes the menu', (tester) async {
        final api = FakeApi(rambles: [balade(1, inDays: 10)]);
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: route == '/' ? '/balades' : '/', size: phone);

          await tester.tap(find.byTooltip('Menu'));
          await tester.pumpAndSettle();
          await tester.tap(find.descendant(of: _menu, matching: find.text(entry)));
          await tester.pumpAndSettle();

          expect(currentLocation(tester), route);
          expect(_menu, findsNothing);
          expectNoOverflow(tester);
        });
      });
    }
  });

  group('the entry of the Espace guide', () {
    for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
      testWidgets('is visible signed out and leads to the login of the Espace guide $name', (tester) async {
        final api = FakeApi(rambles: [balade(1, inDays: 10)]);
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: '/', size: size);

          if (size == phone) {
            await tester.tap(find.byTooltip('Menu'));
            await tester.pumpAndSettle();
            await tester.tap(find.descendant(of: _menu, matching: find.text('Vous êtes guide ? Espace guide')));
          } else {
            await tester.tap(find.descendant(of: _topBar, matching: find.text('Vous êtes guide ?')));
          }
          await tester.pumpAndSettle();

          expect(currentLocation(tester), '/connexion?redirection=%2Fadmin');
        });
      });

      testWidgets('says « Administration » to an administrator $name', (tester) async {
        final api = FakeApi(rambles: [balade(1, inDays: 10)]);
        await withFakeApi(api, () async {
          await pumpManagementApp(tester, api: api, location: '/', user: admin, size: size);

          if (size == phone) {
            await tester.tap(find.byTooltip('Menu'));
            await tester.pumpAndSettle();
          }
          final entry = find.descendant(of: size == phone ? _menu : _topBar, matching: find.text('Administration'));
          expect(entry, findsOneWidget);
          expect(find.textContaining('Vous êtes guide ?'), findsNothing);
          expect(find.text('Se déconnecter'), findsWidgets);

          await tester.tap(entry);
          await tester.pumpAndSettle();
          expect(currentLocation(tester), '/admin');
        });
      });
    }

    testWidgets('a signed-in guide still reads « Vous êtes guide ? Espace guide » in the menu', (tester) async {
      final api = FakeApi(rambles: [balade(1, inDays: 10)], myGuide: vera);
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/', user: guide, size: phone);

        await tester.tap(find.byTooltip('Menu'));
        await tester.pumpAndSettle();
        expect(find.descendant(of: _menu, matching: find.text('Vous êtes guide ? Espace guide')), findsOneWidget);
      });
    });
  });

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the footer ends the page with the groups offer, the contact and the links $name', (tester) async {
      final api = FakeApi(rambles: [balade(1, inDays: 10)]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/', size: size);

        await tester.scrollUntilVisible(find.text('Solde d\'un bon cadeau'), 300, scrollable: find.byType(Scrollable).first);
        await tester.pumpAndSettle();
        for (final text in [
          'Pour les groupes',
          'contact@baladeecologique.com',
          'Les balades',
          'Mes réservations',
          'Instagram',
          'Vous êtes guide ? Espace guide',
        ]) {
          expect(
            find.descendant(of: _footer, matching: find.text(text)),
            findsOneWidget,
            reason: text,
          );
        }
        expectNoOverflow(tester);

        await tester.tap(find.text('Solde d\'un bon cadeau'));
        await tester.pumpAndSettle();
        expect(currentLocation(tester), '/bon-cadeau/solde');
      });
    });
  }

  testWidgets('the public pages and the Espace guide read in Lato, their titles in Zilla Slab', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpManagementApp(tester, api: api, location: '/', user: admin, size: desktop);
      expect(Theme.of(tester.element(find.text('Voir les balades'))).textTheme.bodyMedium?.fontFamily, 'Lato');
      expect(Theme.of(tester.element(find.text('Voir les balades'))).textTheme.displayLarge?.fontFamily, 'Zilla Slab');
      expect(find.byType(ManagementMenu), findsNothing);

      await tester.tap(find.descendant(of: _topBar, matching: find.text('Administration')));
      await tester.pumpAndSettle();
      expect(Theme.of(tester.element(find.byType(ManagementMenu))).textTheme.bodyMedium?.fontFamily, 'Lato');
      expect(Theme.of(tester.element(find.byType(ManagementMenu))).textTheme.displayLarge?.fontFamily, 'Zilla Slab');
    });
  });
}

final _topBar = find.byType(PublicTopBar);
final _menu = find.byType(PublicMenu);
final _footer = find.byType(PublicFooter);
