import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/reservations/reservation_format.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import 'booker_app.dart';
import '../support/fields.dart';

/// Today in the tests: Wednesday 2 December 2026.
final _today = Clock.fixed(DateTime(2026, 12, 2, 9));

const _sizes = [('on a 390 px phone', phone), ('on desktop', desktop)];

/// The balade 3, [inDays] days from today, with an adult and a child tariff and online payment.
Ramble _balade({int inDays = 30, int? placesLeft = 10}) => balade(3, inDays: inDays, placesLeft: placesLeft).copyWith(
  prices: const [
    RamblePrice(label: 'Adulte', amount: 12.5),
    RamblePrice(label: 'Enfant', amount: 6),
  ],
  paymentEnabled: true,
  maxParticipantsPerReservation: 10,
  meetingPoint: 'Parking de l\'étang',
);

/// Opens the booking page of the balade 3 as a visitor, today.
Future<void> _onReservePage(
  WidgetTester tester, {
  required Size size,
  required BookerApi Function() api,
  required Future<void> Function(BookerApi api) check,
}) async {
  await withClock(_today, () async {
    final fake = api();
    await withFakeApi(fake, () async {
      await pumpPublicApp(tester, api: fake, location: '/balades/3/reserver', size: size);
      await check(fake);
      expectNoOverflow(tester);
    });
  });
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

/// The call to book: in the recap on desktop, in the bar at the bottom on a phone.
Finder _book(String label) => find.byWidgetPredicate((w) => w is CallToActionButton && w.label.startsWith(label));

Future<void> _fill(WidgetTester tester, List<String> firstNames, {String email = 'claire@example.com'}) async {
  for (final (i, name) in firstNames.indexed) {
    await tester.enterText(fieldNamed('Prénom').at(i), name);
    await tester.enterText(fieldNamed('Nom').at(i), 'Martin');
  }
  await tester.enterText(fieldNamed('Votre email'), email);
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, size) in _sizes) {
    testWidgets('a visitor books two adults and a child, each tariff taken from the counters, $name', (tester) async {
      await _onReservePage(
        tester,
        size: size,
        api: () => BookerApi(ramble: _balade()),
        check: (api) async {
          expect(find.text('Qui vient\u00a0?'), findsOneWidget);
          expect(find.text('Combien êtes-vous\u00a0?'), findsOneWidget);

          await _tap(tester, find.byTooltip('Ajouter une personne (Adulte)'));
          await _tap(tester, find.byTooltip('Ajouter une personne (Enfant)'));
          await _fill(tester, ['Claire', 'Paul', 'Léo']);

          expect(find.text('31\u00a0€'), findsWidgets, reason: 'the estimated total');
          await _tap(tester, _book('Réserver'));

          final sent = api.created.single;
          expect(sent['contact_email'], 'claire@example.com');
          expect(sent['participants'], [
            {'first_name': 'Claire', 'last_name': 'Martin', 'price_label': 'Adulte', 'is_booker': true},
            {'first_name': 'Paul', 'last_name': 'Martin', 'price_label': 'Adulte', 'is_booker': false},
            {'first_name': 'Léo', 'last_name': 'Martin', 'price_label': 'Enfant', 'is_booker': false},
          ]);
          expect(currentLocation(tester), '/balades/3/reservee');
          expect(find.text('C\'est réservé'), findsOneWidget);
        },
      );
    });
  }

  for (final (name, size) in _sizes) {
    testWidgets('booked within 3 days of the balade, the reservation is confirmed at once, $name', (tester) async {
      await _onReservePage(
        tester,
        size: size,
        api: () => BookerApi(ramble: _balade(inDays: 2)),
        check: (api) async {
          await _fill(tester, ['Claire']);
          await _tap(tester, _book('Réserver'));

          expect(find.text('C\'est réservé et confirmé'), findsOneWidget);
          expect(find.textContaining('confirmée tout de suite'), findsOneWidget);
          expect(find.textContaining('s\'ouvre à la confirmation'), findsNothing, reason: 'the reservation is already confirmed');
          expect(find.text(paymentTiming(pays: true, confirmed: true)), findsOneWidget);
        },
      );
    });

    testWidgets('when everybody does not fit in the places left, the whole reservation goes to the waiting list, $name', (tester) async {
      await _onReservePage(
        tester,
        size: size,
        api: () => BookerApi(ramble: _balade(placesLeft: 1)),
        check: (api) async {
          expect(find.textContaining('liste d\'attente'), findsNothing);
          await _tap(tester, find.byTooltip('Ajouter une personne (Enfant)'));

          expect(find.textContaining('toute la réservation passe en liste d\'attente'), findsOneWidget);
          expect(_book('Réserver'), findsNothing);
          await _fill(tester, ['Claire', 'Léo']);
          await _tap(tester, _book('Liste d\'attente'));

          expect(api.created, hasLength(1));
          expect(find.text('Vous êtes en liste d\'attente'), findsOneWidget);
          expect(find.text('La suite'), findsNothing);
        },
      );
    });
  }

  testWidgets('on a phone, the bar at the bottom tells the estimated total and that nothing is paid today', (tester) async {
    await _onReservePage(
      tester,
      size: phone,
      api: () => BookerApi(ramble: _balade()),
      check: (api) async {
        expect(find.text('12,50\u00a0€'), findsWidgets);
        expect(find.text('estimé, rien à payer aujourd\'hui'), findsOneWidget);
        await _tap(tester, find.byTooltip('Ajouter une personne (Enfant)'));
        expect(find.descendant(of: find.byType(PublicBottomBar), matching: find.text('18,50\u00a0€')), findsOneWidget);
        expect(
          find.descendant(of: find.byType(Ticket), matching: find.text('18,50\u00a0€')),
          findsOneWidget,
          reason: 'the ticket repeats it',
        );
      },
    );
  });

  testWidgets('a missing name is told before anything is sent', (tester) async {
    await _onReservePage(
      tester,
      size: phone,
      api: () => BookerApi(ramble: _balade()),
      check: (api) async {
        await tester.enterText(fieldNamed('Votre email'), 'claire@example.com');
        await _tap(tester, _book('Réserver'));

        expect(api.created, isEmpty);
        expect(find.text('Prénom requis'), findsOneWidget);
        final focused = FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<LabelledField>();
        expect(focused?.label, 'Prénom', reason: 'the focus goes to the first field to correct');
        expect(currentLocation(tester), '/balades/3/reserver');
      },
    );
  });

  testWidgets('a visitor who already booked the balade signs in, then comes back to this page to add participants', (tester) async {
    await _onReservePage(
      tester,
      size: phone,
      api: () => BookerApi(ramble: _balade(), bookings: [bookerReservation()]),
      check: (api) async {
        await _fill(tester, ['Paul']);
        await _tap(tester, _book('Réserver'));

        expect(Uri.parse(currentLocation(tester)).path, '/connexion');
        expect(Uri.parse(currentLocation(tester)).queryParameters, {'email': 'claire@example.com', 'redirection': '/balades/3/reserver'});
      },
    );
  });

  for (final (name, size) in _sizes) {
    testWidgets('a signed-in booker adds participants to their reservation of the balade, $name', (tester) async {
      await withClock(_today, () async {
        final api = BookerApi(ramble: _balade(), bookings: [bookerReservation()]);
        await withFakeApi(api, () async {
          await pumpManagementApp(tester, api: api, location: '/balades/3/reserver', user: booker, size: size);

          expect(find.text('Qui s\'ajoute\u00a0?'), findsOneWidget);
          expect(find.textContaining('compte déjà 2 participants'), findsOneWidget);
          expect(find.text('Je participe moi-même'), findsNothing, reason: 'the booker already comes');
          await tester.enterText(fieldNamed('Prénom'), 'Paul');
          await tester.enterText(fieldNamed('Nom'), 'Martin');
          await _tap(tester, _book('Ajouter'));

          expect(api.added.single['participants'], [
            {'first_name': 'Paul', 'last_name': 'Martin', 'price_label': 'Adulte', 'is_booker': false},
          ]);
          expect(currentLocation(tester), '/mes-reservations/12');
          expectNoOverflow(tester);
        });
      });
    });
  }
}
