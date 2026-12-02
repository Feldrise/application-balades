import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart' show balade;
import 'login_app.dart';

Future<void> _logIn(WidgetTester tester, String email) async {
  await enterEmail(tester, email);
  await enterCode(tester, goodCode);
}

void main() {
  group('landing after login', () {
    testWidgets('an admin lands on the management area', (tester) async {
      final api = LoginApi(accounts: [adminUser]);
      await withFakeApi(api, () async {
        await pumpSignedOutApp(tester, api: api, location: '/connexion');
        await _logIn(tester, 'admin@example.com');
        expect(currentLocation(tester), '/admin');
      });
    });

    testWidgets('a guide lands on the management area', (tester) async {
      final api = LoginApi(accounts: [guideUser]);
      await withFakeApi(api, () async {
        await pumpSignedOutApp(tester, api: api, location: '/connexion');
        await _logIn(tester, 'vera@example.com');
        expect(currentLocation(tester), '/admin');
      });
    });

    testWidgets('a booker lands on Mes réservations', (tester) async {
      final api = LoginApi(accounts: [booker]);
      await withFakeApi(api, () async {
        await pumpSignedOutApp(tester, api: api, location: '/connexion');
        await _logIn(tester, 'claire@example.com');
        expect(currentLocation(tester), '/mes-reservations');
      });
    });

    testWidgets('an explicit redirection wins over the landing of the role', (tester) async {
      final api = LoginApi(accounts: [adminUser]);
      await withFakeApi(api, () async {
        await pumpSignedOutApp(tester, api: api, location: '/connexion?redirection=%2Fmes-reservations%3Fajouter%3D12');
        await _logIn(tester, 'admin@example.com');
        expect(currentLocation(tester), '/mes-reservations?ajouter=12');
      });
    });
  });

  testWidgets('opening the management area signed out goes through the single login and back to the page asked', (tester) async {
    final api = LoginApi(accounts: [adminUser]);
    await withFakeApi(api, () async {
      await pumpSignedOutApp(tester, api: api, location: '/admin/guides');

      expect(currentLocation(tester), '/connexion?redirection=%2Fadmin%2Fguides');
      expect(find.text('Administration'), findsNothing);
      expect(find.widgetWithText(TextFormField, 'Adresse email'), findsOneWidget);

      await _logIn(tester, 'admin@example.com');
      expect(currentLocation(tester), '/admin/guides');
    });
  });

  for (final size in [phone, desktop]) {
    testWidgets('a signed-in booker signs out from the public site, without « Mon compte » nor « Aide » (${size.width.toInt()} px)', (tester) async {
      final api = LoginApi(accounts: [booker]);
      await withFakeApi(api, () async {
        await pumpSignedOutApp(tester, api: api, location: '/connexion', size: size);
        await _logIn(tester, 'claire@example.com');
        expect(currentLocation(tester), '/mes-reservations');

        /// Where signing in and out are: the menu of a phone, the footer on desktop.
        Future<Finder> openAccountLinks() async {
          if (size == phone) {
            await tester.tap(find.byTooltip('Menu'));
            await tester.pumpAndSettle();
            return find.byType(PublicMenu);
          }
          final footer = find.byType(PublicFooter);
          await tester.ensureVisible(footer);
          await tester.pumpAndSettle();
          return footer;
        }

        var links = await openAccountLinks();
        for (final gone in ['Mon compte', 'Aide']) {
          expect(find.text(gone), findsNothing, reason: '$gone was an empty page');
        }
        expect(find.text('Administration'), findsNothing);

        await tester.tap(find.descendant(of: links, matching: find.text('Se déconnecter')));
        await tester.pumpAndSettle();
        expect(find.byType(PublicMenu), findsNothing);

        links = await openAccountLinks();
        expect(find.descendant(of: links, matching: find.text('Se connecter')), findsOneWidget);
        expect(find.text('Se déconnecter'), findsNothing);
      });
    });
  }

  testWidgets('a signed-in guide keeps the entry of the Espace guide in the top bar', (tester) async {
    final api = LoginApi(accounts: [guideUser], rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpSignedOutApp(tester, api: api, location: '/connexion?redirection=%2Fbalades', size: desktop);
      await _logIn(tester, 'vera@example.com');

      expect(currentLocation(tester), '/balades');
      await tester.tap(find.descendant(of: find.byType(PublicTopBar), matching: find.text('Vous êtes guide ?')));
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/admin');
    });
  });
}
