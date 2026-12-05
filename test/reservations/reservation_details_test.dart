import 'dart:convert';

import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/reservations/widgets/tunnel_kit.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../public/public_app.dart';
import '../support/fake_url_launcher.dart';
import 'booker_app.dart';

/// Before the confirmation period of the balade, held on 1 December 2026: it opens on 28 November.
final _beforePeriod = Clock.fixed(DateTime.utc(2026, 11, 20, 10));

/// Within the confirmation period: from 28 November until the deadline, 30 November in the evening.
final _withinPeriod = Clock.fixed(DateTime.utc(2026, 11, 29, 10));

/// Once the deadline has passed.
final _afterDeadline = Clock.fixed(DateTime.utc(2026, 12, 1, 6));

/// A week after the balade.
final _afterBalade = Clock.fixed(DateTime.utc(2026, 12, 8, 10));

const _sizes = [('on a 390 px phone', phone), ('on desktop', desktop)];

/// Opens the reservation 12 of the booker at [now], on a screen of [size], and runs [check] on it.
Future<void> _onDetail(WidgetTester tester, {required BookerApi api, Clock? now, Size size = phone, required Future<void> Function() check}) async {
  await withFakeApi(api, () async {
    await withClock(now ?? _withinPeriod, () async {
      await pumpManagementApp(tester, api: api, location: '/mes-reservations/12', user: booker, size: size);
      await check();
      expectNoOverflow(tester);
    });
  });
}

BookerApi _api({
  List<Guide> guides = const [guideWithPhone],
  String status = 'pending',
  int amountPaid = 0,
  bool paymentEnabled = true,
  List<Map<String, Object?>>? participants,
  String? meetingPoint = 'Parking de l\'étang, Paimpont',
}) => BookerApi(
  ramble: publicBalade(guides: guides, meetingPoint: meetingPoint).copyWith(paymentEnabled: paymentEnabled),
  bookings: [bookerReservation(status: status, amountPaid: amountPaid, participants: participants)],
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

Finder _call(String label) => find.widgetWithText(CallToActionButton, label);

void main() {
  for (final (name, size) in _sizes) {
    testWidgets('a confirmed reservation still to pay shows its confirmation as done, $name', (tester) async {
      await _onDetail(
        tester,
        api: _api(status: 'confirmed'),
        size: size,
        check: () async {
          expect(find.text('Confirmée · à payer'), findsOneWidget);
          expect(find.textContaining('Vous confirmez qui vient'), findsNothing);
          expect(find.textContaining('Votre réservation est confirmée.'), findsOneWidget);
          expect(find.descendant(of: find.byType(StepsTimeline), matching: find.byIcon(Icons.check)), findsNWidgets(2));
        },
      );
    });

    testWidgets('the meeting step names the meeting point without a preposition, $name', (tester) async {
      await _onDetail(
        tester,
        api: _api(),
        size: size,
        check: () async {
          expect(find.text('Rendez-vous : Parking de l\'étang, Paimpont, avec Vera.'), findsOneWidget);
        },
      );
    });

    testWidgets('a reservation to confirm now says so first, with the call to confirm and pay and the dated steps, $name', (tester) async {
      await _onDetail(
        tester,
        api: _api(),
        size: size,
        check: () async {
          expect(find.text('MA RÉSERVATION'), findsOneWidget);
          expect(find.text('Sortie champignons'), findsOneWidget);
          expect(find.text('À confirmer maintenant'), findsOneWidget);
          expect(find.textContaining('Confirmez qui vient avant le 30 novembre'), findsOneWidget);
          expect(find.textContaining('sinon la réservation est annulée'), findsOneWidget);
          expect(find.textContaining('payez avant'), findsNothing, reason: 'a place is freed for lack of confirmation, never of payment');
          expect(find.textContaining('même après la balade'), findsWidgets);
          expect(find.textContaining('DU 28 NOVEMBRE AU 30 NOVEMBRE'), findsOneWidget);
          expect(find.textContaining('Vous confirmez qui vient et payez'), findsNothing);

          await _tap(tester, _call('Confirmer et payer 18,50\u00a0€'));
          expect(currentLocation(tester), '/mes-reservations/12/confirmer');
        },
      );
    });

    testWidgets('the meeting point, the guide and what to bring are set apart, $name', (tester) async {
      final launcher = FakeUrlLauncher.install();
      await _onDetail(
        tester,
        api: _api(),
        size: size,
        check: () async {
          expect(find.text('RENDEZ-VOUS'), findsOneWidget);
          expect(find.text('Parking de l\'étang, Paimpont'), findsOneWidget);
          expect(find.text('VOTRE GUIDE'), findsOneWidget);
          expect(find.text('Vera Lemoine'), findsOneWidget);
          expect(find.textContaining('12 34 56 78'), findsOneWidget);
          expect(find.text('À PRÉVOIR'), findsOneWidget);
          expect(find.text('Chaussures de marche et une gourde'), findsOneWidget);
          expect(find.text('Savoir marcher deux heures'), findsOneWidget);

          await _tap(tester, find.text('Ouvrir dans Maps'));
          await _tap(tester, find.text('Appeler'));
          await _tap(tester, find.text('Écrire'));
          expect(launcher.launched, hasLength(3));
          expect(launcher.launched.last, 'mailto:vera@example.com');
        },
      );
    });
  }

  for (final (name, size) in _sizes) {
    testWidgets('a participant is modified in place, without a dialog, $name', (tester) async {
      final api = _api();
      await _onDetail(
        tester,
        api: api,
        size: size,
        check: () async {
          await _tap(tester, find.text('Modifier').last);
          expect(find.byType(Dialog), findsNothing);
          expect(find.widgetWithText(TextFormField, 'Léo'), findsOneWidget);
          await tester.enterText(find.widgetWithText(TextFormField, 'Léo'), 'Léon');
          await _tap(tester, find.text('Enregistrer'));

          expect(jsonDecode(api.requests.where((r) => r.method == 'PUT').single.body), {'first_name': 'Léon', 'last_name': 'Martin', 'price_label': 'Enfant'});
          expect(find.text('Léon Martin'), findsOneWidget);
          expect(find.widgetWithText(TextFormField, 'Léon'), findsNothing, reason: 'saved, the line is read again');
        },
      );
    });

    testWidgets('a participant removed from a paid reservation, then the reservation cancelled, invite to contact the guide on the page, $name', (
      tester,
    ) async {
      await _onDetail(
        tester,
        api: _api(status: 'confirmed', amountPaid: 1850),
        size: size,
        check: () async {
          expect(find.textContaining('Aucun remboursement n\'est automatique'), findsNothing);

          await _tap(tester, find.text('Retirer').last);
          await _tap(tester, find.widgetWithText(FilledButton, 'Retirer'));
          expect(find.byType(Dialog), findsNothing, reason: 'the invitation is not a dialog');
          expect(find.textContaining('Aucun remboursement n\'est automatique'), findsOneWidget);

          await _tap(tester, find.text('Annuler la réservation'));
          await _tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Annuler la réservation')));
          expect(find.byType(Dialog), findsNothing);
          expect(find.text('Annulée'), findsOneWidget);
          expect(find.textContaining('Aucun remboursement n\'est automatique'), findsOneWidget);
        },
      );
    });
  }

  testWidgets('a guide without a phone is written to only', (tester) async {
    const noPhone = Guide(7, firstName: 'Vera', lastName: 'Lemoine', email: 'vera@example.com', isActive: true);
    await _onDetail(
      tester,
      api: _api(guides: const [noPhone]),
      check: () async {
        expect(find.text('Écrire'), findsOneWidget);
        expect(find.text('Appeler'), findsNothing);
      },
    );
  });

  testWidgets('a balade with several guides lists each of them', (tester) async {
    const second = Guide(8, firstName: 'Val', lastName: 'Morin', email: 'val@example.com', phone: '+33687654321', isActive: true);
    await _onDetail(
      tester,
      api: _api(guides: const [guideWithPhone, second]),
      check: () async {
        expect(find.text('VOS GUIDES'), findsOneWidget);
        expect(find.text('Vera Lemoine'), findsOneWidget);
        expect(find.text('Val Morin'), findsOneWidget);
      },
    );
  });

  testWidgets('before the confirmation period, the reservation tells when it will be confirmed, without call', (tester) async {
    await _onDetail(
      tester,
      api: _api(),
      now: _beforePeriod,
      check: () async {
        expect(find.text('Réservée · à confirmer'), findsOneWidget);
        expect(find.textContaining('Vous confirmerez qui vient entre le 28 novembre et le 30 novembre'), findsOneWidget);
        expect(find.textContaining('et paierez entre'), findsNothing);
        expect(find.byType(CallToActionButton), findsNothing);
      },
    );
  });

  testWidgets('once the deadline has passed, the reservation can no longer be confirmed', (tester) async {
    await _onDetail(
      tester,
      api: _api(),
      now: _afterDeadline,
      check: () async {
        expect(find.textContaining('Le délai de confirmation est dépassé'), findsOneWidget);
        expect(find.byType(CallToActionButton), findsNothing);
      },
    );
  });

  testWidgets('a confirmed and paid reservation is in order', (tester) async {
    await _onDetail(
      tester,
      api: _api(status: 'confirmed', amountPaid: 1850),
      check: () async {
        expect(find.text('Confirmée · payée'), findsOneWidget);
        expect(find.textContaining('Tout est en ordre'), findsOneWidget);
        expect(find.text('Payé par carte'), findsOneWidget);
        expect(find.text('Tout est payé'), findsOneWidget);
        expect(find.byType(CallToActionButton), findsNothing);
        expect(find.text('Modifier'), findsNothing, reason: 'a paid reservation keeps its participants');
        expect(find.text('Retirer'), findsNWidgets(2));
      },
    );
  });

  testWidgets('the balance of a confirmed reservation is still paid after the balade', (tester) async {
    await _onDetail(
      tester,
      api: _api(status: 'confirmed'),
      now: _afterBalade,
      check: () async {
        expect(find.text('Confirmée · à payer'), findsOneWidget);
        expect(find.text('Reste à payer'), findsOneWidget);
        await _tap(tester, _call('Payer 18,50\u00a0€'));
        expect(currentLocation(tester), '/mes-reservations/12/paiement');
      },
    );
  });

  testWidgets('a reservation in the waiting list says it will pass as a whole', (tester) async {
    await _onDetail(
      tester,
      api: _api(status: 'waiting_list'),
      check: () async {
        expect(find.text('Liste d\'attente'), findsOneWidget);
        expect(find.textContaining('Vous passerez en entier'), findsOneWidget);
      },
    );
  });

  testWidgets('the booker modifies, removes and adds participants, and cancels the reservation', (tester) async {
    final api = _api();
    await _onDetail(
      tester,
      api: api,
      check: () async {
        expect(find.text('Claire Martin (vous)'), findsOneWidget);
        expect(find.text('Adulte · 12,50\u00a0€'), findsOneWidget);
        expect(find.text('Modifier'), findsNWidgets(2));

        await _tap(tester, find.text('Retirer').last);
        await _tap(tester, find.widgetWithText(FilledButton, 'Retirer'));
        expect(api.requests.where((r) => r.method == 'DELETE').single.url.path, endsWith('/reservations/12/participants/2'));
        expect(find.text('Léo Martin'), findsNothing);

        await _tap(tester, find.text('Annuler la réservation'));
        await _tap(tester, find.descendant(of: find.byType(AlertDialog), matching: find.widgetWithText(FilledButton, 'Annuler la réservation')));
        expect(api.requests.where((r) => r.method == 'PUT').single.url.path, endsWith('/reservations/12/cancel'));
        expect(find.text('Annulée'), findsOneWidget);
        expect(find.text('Annuler la réservation'), findsNothing);
        expect(find.text('Retirer'), findsNothing);
      },
    );
  });

  testWidgets('« + Ajouter des participants » leads to the booking page of the balade', (tester) async {
    await _onDetail(
      tester,
      api: _api(),
      check: () async {
        await _tap(tester, find.text('+ Ajouter des participants'));
        expect(currentLocation(tester), '/balades/3/reserver');
      },
    );
  });

  testWidgets('the title leads to the balade', (tester) async {
    await _onDetail(
      tester,
      api: _api(),
      check: () async {
        await _tap(tester, find.text('Sortie champignons'));
        expect(currentLocation(tester), '/balades/3');
      },
    );
  });

  testWidgets('the unknown tariff of a migrated participant is to be specified, never free', (tester) async {
    await _onDetail(
      tester,
      api: _api(
        participants: [
          {'id': 1, 'first_name': 'Claire', 'last_name': 'Martin', 'price_label': 'Adulte', 'price_amount': 12.5, 'is_booker': true},
          {'id': 2, 'first_name': 'Paul', 'last_name': 'Martin', 'price_label': '', 'price_amount': 0, 'price_missing': true},
        ],
      ),
      check: () async {
        expect(find.text('Tarif à préciser'), findsOneWidget);
        expect(find.text('Gratuit'), findsNothing);
      },
    );
  });

  testWidgets('a balade that could not be loaded leaves the reservation readable', (tester) async {
    final api = BookerApi(ramble: publicBalade(id: 99), bookings: [bookerReservation()]);
    await _onDetail(
      tester,
      api: api,
      check: () async {
        expect(find.textContaining('n\'ont pas pu être chargés'), findsOneWidget);
        expect(find.text('Claire Martin (vous)'), findsOneWidget);
      },
    );
  });

  testWidgets('a visitor is asked to sign in, and comes back to the reservation', (tester) async {
    final api = _api();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/mes-reservations/12', size: phone);

      expect(find.text('Connectez-vous pour voir votre réservation'), findsOneWidget);
      await _tap(tester, find.widgetWithText(FilledButton, 'Se connecter'));
      expect(currentLocation(tester), '/connexion?redirection=%2Fmes-reservations%2F12');
    });
  });
}
