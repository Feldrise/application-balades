import 'package:balade/features/gift_vouchers/widgets/voucher_preview.dart';
import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../gift_vouchers/gift_voucher_api.dart';
import '../management/management_app.dart';
import '../reservations/booker_app.dart';
import '../support/fonts.dart';
import '../support/large_text.dart';
import 'public_app.dart';

/// What the design system asks of every public page: one yellow button, one scene, texts and targets big enough, a page
/// that holds with a text twice as large, and nothing that moves when the device asks for it.

/// Friday 20 November 2026.
final _today = DateTime(2026, 11, 20, 8);

const _vera = Guide(2, firstName: 'Vera', lastName: 'Lorenzetti', email: 'vera@example.com', phone: '+33612345678', isActive: true);
const _val = Guide(6, firstName: 'Val', lastName: 'Fortina', email: 'val@example.com', isActive: true);

Ramble _ramble(int id, String title, {required int inDays, int? placesLeft = 8, List<Guide> guides = const [_vera]}) =>
    balade(id, inDays: inDays, title: title, guides: guides, placesLeft: placesLeft).copyWith(
      description: 'Une matinée en forêt de Paimpont pour apprendre à reconnaître les champignons d\'automne avec une guide.',
      meetingPoint: 'Parking de l\'étang',
      estimatedDuration: const Duration(hours: 2, minutes: 30),
      equipmentNeeded: 'Chaussures de marche et une gourde',
      prerequisites: 'Savoir marcher deux heures',
      paymentEnabled: true,
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant (moins de 15 ans), étudiant', amount: 6),
      ],
    );

List<Ramble> _programme() => [
  _ramble(3, 'Initiation à la cueillette des champignons', inDays: 11),
  _ramble(8, 'Initiation à la cueillette des champignons', inDays: 13),
  _ramble(4, 'Oiseaux du canal d\'Ille-et-Rance', inDays: 4, placesLeft: 2),
  _ramble(6, 'Arbres remarquables de Brocéliande', inDays: 15, placesLeft: 0, guides: const [_vera, _val]),
];

const _visited = [
  '/',
  '/balades',
  '/balades/3',
  '/balades/6',
  '/balades/3/reserver',
  '/bon-cadeau',
  '/bon-cadeau/solde',
  '/connexion',
  '/mes-reservations',
  '/nulle-part',
];
const _booked = ['/mes-reservations', '/mes-reservations/12', '/mes-reservations/12/confirmer', '/mes-reservations/13/paiement', '/mes-reservations/14/payee'];

/// What holds texts that belong to a drawing: the voucher drawn to scale, and the initials in place of a portrait.
const _drawings = {VoucherPreview, GuidePhoto};

/// Opens [location] as a visitor, or as the booker of three reservations, and runs [check] on it.
Future<void> _onPage(WidgetTester tester, String location, {required bool booked, required Size size, required Future<void> Function() check}) =>
    withClock(Clock.fixed(booked ? DateTime.utc(2026, 11, 29, 10) : _today), () async {
      if (booked) {
        final api = BookerApi(
          ramble: publicBalade(guides: const [guideWithPhone]),
          bookings: [
            bookerReservation(id: 12),
            bookerReservation(id: 13, status: 'confirmed'),
            bookerReservation(id: 14, status: 'confirmed', amountPaid: 1850),
          ],
        );
        await withFakeApi(api, () async {
          await pumpManagementApp(tester, api: api, location: location, user: booker, size: size);
          await check();
        });
      } else {
        final api = GiftVoucherApi(rambles: _programme(), guides: const [_vera, _val]);
        await withFakeApi(api, () async {
          await pumpPublicApp(tester, api: api, location: location, size: size);
          await check();
        });
      }
    });

void main() {
  setUpAll(loadAppFonts);

  for (final (location, booked) in [for (final page in _visited) (page, false), for (final page in _booked) (page, true)]) {
    final who = booked ? 'signed in' : 'signed out';
    for (final (name, size) in [('on a 390 px phone', phone), ('on desktop', desktop)]) {
      testWidgets('$location, $who, $name: one yellow button and one scene at most, no text too small', (tester) async {
        await _onPage(
          tester,
          location,
          booked: booked,
          size: size,
          check: () async {
            expect(find.byType(CallToActionButton).evaluate().length, lessThanOrEqualTo(1));
            expect(find.byType(Scene).evaluate().length, lessThanOrEqualTo(1));
            expect(find.byType(PriceOval).evaluate().where((oval) => (oval.widget as PriceOval).scale == 1).length, lessThanOrEqualTo(1));
            for (final element in find.byType(Text).evaluate()) {
              if (element.findAncestorWidgetOfExactType<PriceOval>() != null || element.findAncestorWidgetOfExactType<LayoutBuilder>() != null) continue;
              final style = DefaultTextStyle.of(element).style.merge((element.widget as Text).style);
              expect(style.fontSize, greaterThanOrEqualTo(Valeurs.texte14), reason: '${element.widget}');
              expect(style.fontFamily, anyOf(Valeurs.policeTexte, Valeurs.policeTitre), reason: '${element.widget}');
            }
            expectNoOverflow(tester);
          },
        );
      });
    }

    for (final (name, size) in [('at 390 px', const Size(390, 9000)), ('on desktop', const Size(1440, 9000))]) {
      testWidgets('$location, $who: $name, a text twice as large is twice as large, and reads whole', (tester) async {
        await atTwiceTheText(
          tester,
          () => _onPage(
            tester,
            location,
            booked: booked,
            size: size,
            check: () async {
              expect(shrunkTexts(tester, drawings: _drawings), isEmpty);
              expect(unreadableTexts(tester).where((text) => !text.contains('XXXX-XXXX')), isEmpty);
              expectNoOverflow(tester);
            },
          ),
        );
      });
    }

    testWidgets('$location, $who: every target is 44 px at least, and has a name', (tester) async {
      final semantics = tester.ensureSemantics();
      // As high as the whole page: a target out of the screen is not measured
      await _onPage(
        tester,
        location,
        booked: booked,
        size: const Size(390, 9000),
        check: () async {
          await expectLater(
            tester,
            meetsGuideline(const MinimumTapTargetGuideline(size: Size(44, 44), link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum')),
          );
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        },
      );
      semantics.dispose();
    });
  }

  testWidgets('« Offrir un bon cadeau » is white in the top bar, the yellow stays in the page', (tester) async {
    await _onPage(
      tester,
      '/',
      booked: false,
      size: desktop,
      check: () async {
        final bar = find.byType(PublicTopBar);
        expect(find.descendant(of: bar, matching: find.widgetWithText(OutlinedButton, 'Offrir un bon cadeau')), findsOneWidget);
        expect(find.descendant(of: bar, matching: find.byType(CallToActionButton)), findsNothing);
      },
    );
  });

  testWidgets('the first stop of the keyboard, « Aller au contenu », goes past the top bar', (tester) async {
    await _onPage(
      tester,
      '/',
      booked: false,
      size: desktop,
      check: () async {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(find.text('Aller au contenu')).dy, greaterThan(0), reason: 'it shows once reached');

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(focused.findAncestorWidgetOfExactType<PublicPage>(), isNotNull);
        expect(focused.findAncestorWidgetOfExactType<PublicTopBar>(), isNull);
        expect(tester.getTopLeft(find.text('Aller au contenu')).dy, lessThan(0));
      },
    );
  });

  testWidgets('nothing moves when the device asks for fewer animations: the yellow button goes down at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _onPage(
      tester,
      '/',
      booked: false,
      size: phone,
      check: () async {
        final button = find.descendant(of: find.byType(CallToActionButton), matching: find.byType(AnimatedContainer));
        expect(tester.widget<AnimatedContainer>(button).duration, Duration.zero);
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );
  });
}
