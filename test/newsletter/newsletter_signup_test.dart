import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/newsletter/newsletter_signup.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../gift_vouchers/gift_voucher_api.dart';
import '../management/management_app.dart';
import '../public/public_app.dart';

/// The subscription form of the page body, not the footer's.
Finder _signupOnPage() => _pageSignups().first;

Finder _within(Finder signup, Finder matching) => find.descendant(of: signup, matching: matching);

Future<void> _subscribe(WidgetTester tester, Finder signup, String email) async {
  final field = _within(signup, find.byType(TextFormField));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, email);
  final button = _within(signup, find.text('M\'inscrire'));
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('subscribing asks to confirm from the mailbox $name', (tester) async {
      final api = FakeApi();
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: size);

        await _subscribe(tester, _signupOnPage(), ' lea@example.com ');

        expect(api.newsletterSubscriptions, ['lea@example.com']);
        expect(find.text('Vérifiez votre boîte mail pour confirmer votre inscription'), findsOneWidget);
        expect(_within(_signupOnPage(), find.text('M\'inscrire')), findsNothing);
        expectNoOverflow(tester);
      });
    });
  }

  testWidgets('an email the app can tell wrong is not sent', (tester) async {
    final api = FakeApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

      await _subscribe(tester, _signupOnPage(), 'lea@');

      expect(api.newsletterSubscriptions, isEmpty);
      expect(_within(_signupOnPage(), find.text('Indiquez un email valide.')), findsOneWidget);
    });
  });

  for (final (refusal, message) in [
    (refusal(400, 'invalid_email'), 'Cet email n\'est pas valide. Vérifiez votre saisie.'),
    (refusal(429, 'too_many_attempts'), 'Trop d\'inscriptions depuis votre connexion. Réessayez dans une heure.'),
    (refusal(503, 'newsletter_unavailable'), 'L\'inscription à la newsletter est momentanément indisponible. Réessayez un peu plus tard.'),
    (http.Response('oops', 500), 'Une erreur est survenue. Réessayez dans un instant.'),
  ]) {
    testWidgets('a subscription refused with ${refusal.statusCode} tells « $message », and can be tried again', (tester) async {
      final api = FakeApi()..newsletterRefusal = refusal;
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde', size: phone);

        await _subscribe(tester, _signupOnPage(), 'lea@example.com');

        expect(_within(_signupOnPage(), find.text(message)), findsOneWidget);
        expect(find.text('Vérifiez votre boîte mail pour confirmer votre inscription'), findsNothing);
        expectNoOverflow(tester);

        api.newsletterRefusal = null;
        await _subscribe(tester, _signupOnPage(), 'lea@example.com');
        expect(api.newsletterSubscriptions, ['lea@example.com']);
        expect(find.text(message), findsNothing);
      });
    });
  }

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the link of the voucher email, /bon-cadeau/solde#newsletter, shows the subscription form $name', (tester) async {
      final api = FakeApi();
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/bon-cadeau/solde#newsletter', size: size);

        final button = _within(_signupOnPage(), find.text('M\'inscrire'));
        expect(tester.getRect(button).bottom, inInclusiveRange(0, size.height), reason: 'scrolled down to the form');
        expectNoOverflow(tester);
      });
    });
  }

  for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
    testWidgets('the footer of every public page subscribes to the newsletter $name', (tester) async {
      final api = FakeApi(rambles: [balade(1, inDays: 10)]);
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: '/', size: size);

        final signup = find.descendant(of: find.byType(PublicFooter), matching: find.byType(NewsletterSignup));
        expect(signup, findsOneWidget);
        await _subscribe(tester, signup, 'lea@example.com');

        expect(api.newsletterSubscriptions, ['lea@example.com']);
        expect(_within(signup, find.text('Vérifiez votre boîte mail pour confirmer votre inscription')), findsOneWidget);
        expectNoOverflow(tester);
      });
    });
  }

  group('in the empty states', () {
    for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
      testWidgets('a catalogue with no balade offers the newsletter $name', (tester) async {
        await _on(tester, '/balades', size, () => [], () async {
          expect(find.text('Aucune balade ne correspond'), findsOneWidget);
          await _subscribe(tester, _signupOnPage(), 'lea@example.com');
          expect(find.text('Vérifiez votre boîte mail pour confirmer votre inscription'), findsOneWidget);
        });
      });

      testWidgets('the end of the catalogue, with no later month, offers the newsletter $name', (tester) async {
        await _on(tester, '/balades', size, () => [balade(1, inDays: 3)], () async {
          expect(find.textContaining('C\'est tout pour l\'instant'), findsOneWidget);
          expect(_pageSignups(), findsOneWidget);
        });
      });

      testWidgets('a home page with no balade to come offers the newsletter $name', (tester) async {
        await _on(tester, '/', size, () => [], () async {
          expect(find.text('Les prochaines dates arrivent bientôt.'), findsOneWidget);
          await _subscribe(tester, _signupOnPage(), 'lea@example.com');
          expect(find.text('Vérifiez votre boîte mail pour confirmer votre inscription'), findsOneWidget);
        });
      });
    }

    testWidgets('a home page with balades to come leaves the newsletter to the footer', (tester) async {
      await _on(tester, '/', phone, () => [balade(1, inDays: 3)], () async {
        expect(_pageSignups(), findsNothing);
      });
    });
  });
}

/// The subscription forms of the page body, outside the footer.
Finder _pageSignups() => find.byElementPredicate(
  (element) => element.widget is NewsletterSignup && element.findAncestorWidgetOfExactType<PublicFooter>() == null,
  description: 'NewsletterSignup outside the footer',
);

/// Runs [body] on [location], on Sunday 29 November 2026, with the balades [rambles] makes served by the API.
Future<void> _on(WidgetTester tester, String location, Size size, List<Ramble> Function() rambles, Future<void> Function() body) =>
    withClock(Clock.fixed(DateTime(2026, 11, 29, 8)), () async {
      final api = FakeApi(rambles: rambles());
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: location, size: size);
        await body();
        expectNoOverflow(tester);
      });
    });
