import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_form_field/phone_form_field.dart';

import '../gift_vouchers/gift_voucher_api.dart';
import '../public/public_app.dart' show expectNoOverflow;
import '../support/fake_url_launcher.dart';
import '../support/fonts.dart';
import '../support/large_text.dart';
import 'management_app.dart';

/// What the design system asks of the Espace guide: a green menu and dense tables, no scene, no ticket, no cover photo,
/// the yellow for what waits for an action and nothing else, every status in words, targets big enough, a page that
/// holds with a text twice as large.

/// An admin who also manages the payments: the account with the most entries in the menu.
final _paymentsAdmin = AuthedUser(
  user: const User(1, email: 'admin@example.com', roles: ['admin'], permissions: ['create:ramble', 'update:ramble', 'delete:ramble', 'view:all-registrations', 'manage:payments']),
  token: 'admin-token',
);

final _paidGuide = AuthedUser(
  user: guide.user.copyWith(permissions: [...guide.user.permissions, 'configure:guide-payments:self']),
  token: 'guide-token',
);

Ramble _full(Ramble ramble) => ramble.copyWith(
  description: 'Une matinée en forêt.',
  meetingPoint: 'Parking de l\'étang',
  coverImage: 'cover.jpg',
  estimatedDuration: const Duration(hours: 2, minutes: 30),
  prices: const [
    RamblePrice(label: 'Adulte', amount: 12),
    RamblePrice(label: 'Enfant', amount: 6),
  ],
);

List<Map<String, Object?>> _reservations() => [
  for (final (id, status, first) in [(1, 'confirmed', 'Nadia'), (2, 'pending', 'Claire'), (3, 'waiting_list', 'Lucie'), (4, 'cancelled', 'Louis')])
    reservation(
      id,
      status: status,
      email: '${first.toLowerCase()}@example.com',
      phone: '06 12 34 56 78',
      amountPaid: id == 1 ? 1200 : 0,
      ramble: {'title': 'Sortie champignons', 'date': '2026-11-14T10:00:00Z'},
      participants: [participant(id, first, 'Exemple', isBooker: true, priceMissing: id == 3)],
    ),
];

GiftVoucherApi _api() => GiftVoucherApi(
  rambles: [
    _full(balade(1, inDays: 0, placesLeft: 7)),
    _full(balade(2, inDays: 40, title: 'Les traces dans la boue', published: false, max: null)),
    _full(balade(3, inDays: 50, title: 'Les vrais monstres de la nuit', guides: [val], placesLeft: 0)),
  ],
  guides: [vera.copyWith(paymentEnabled: true), val.copyWith(isActive: false)],
  collectorId: 7,
  myGuide: vera,
  access: const {'manage': true, 'offer': true},
  managed: [
    managedVoucher(1, 'ABCD-EFGH-JKMN-PQRS', buyerEmail: 'alice@example.com', uses: [managedUse(1, amount: 1200)]),
    managedVoucher(2, 'CNCL-ABCD-EFGH-JKMN', status: 'cancelled', cancellationReason: 'Erreur'),
  ],
  debts: {
    'debts': [
      guideBalance(8, 'Val Morin', [debtLine(1, amount: 4000)]),
    ],
    'offered': [
      guideBalance(8, 'Val Morin', [debtLine(2, amount: 1000)]),
    ],
  },
  payouts: [payout(1, amount: 3000), payout(2, cancelled: true)],
  owed: {
    'due': [
      guideBalance(8, 'Val Morin', [debtLine(1, amount: 4000)]),
    ],
    'payouts': [payout(1, amount: 3000)],
    'offered': [],
  },
)..reservations.addAll(_reservations());

final _pages = [
  ('/admin', _paymentsAdmin),
  ('/admin', guide),
  ('/admin/balade/1', _paymentsAdmin),
  ('/admin/nouvelle-balade', _paymentsAdmin),
  ('/admin/modifier-balade/1', _paymentsAdmin),
  ('/admin/reservations', _paymentsAdmin),
  ('/admin/guides', _paymentsAdmin),
  ('/admin/bons-cadeaux', _paymentsAdmin),
  ('/admin/bons-cadeaux/1', _paymentsAdmin),
  ('/admin/bons-cadeaux/offrir', _paymentsAdmin),
  ('/admin/bons-cadeaux/reversements', _paymentsAdmin),
  ('/admin/bons-cadeaux/reversements/nouveau?collecteur=7&guide=8', _paymentsAdmin),
  ('/admin/parametres', _paymentsAdmin),
  ('/admin/mon-profil', _paidGuide),
  ('/admin/mon-profil/bons-cadeaux', guide),
];

Future<void> _onPage(WidgetTester tester, String location, AuthedUser user, Size size, Future<void> Function() check) async {
  final api = _api();
  await withFakeApi(api, () async {
    await pumpManagementApp(tester, api: api, location: location, user: user, size: size);
    expect(currentLocation(tester), location);
    await check();
  });
}

final _scale = {Valeurs.texte13, Valeurs.texte14, Valeurs.texte16, Valeurs.texte17, Valeurs.texte20, Valeurs.texte26, Valeurs.texte35};

/// The sizes and the fonts of every text on the screen; 13 px in the tables only.
void _expectTextsOfTheDesignSystem() {
  for (final element in find.byType(RichText).evaluate()) {
    // The arrow of the phone field is drawn by its package
    if (element.findAncestorWidgetOfExactType<CountryButton>() != null) continue;
    final inTable = element.findAncestorWidgetOfExactType<ManagementTable>() != null;
    void check(InlineSpan span, TextStyle? inherited) {
      if (span is! TextSpan) return;
      final style = (inherited ?? const TextStyle()).merge(span.style);
      if (span.text?.trim().isNotEmpty == true && style.fontFamily != 'Lucide') {
        expect(style.fontSize, isIn(_scale), reason: span.text);
        if (!inTable) expect(style.fontSize, greaterThanOrEqualTo(Valeurs.texte14), reason: span.text);
        expect(style.fontFamily, anyOf(Valeurs.policeTexte, Valeurs.policeTitre), reason: span.text);
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        check(child, style);
      }
    }

    check((element.widget as RichText).text, null);
  }
}

/// The words on a yellow background.
List<String?> _wordsInYellow(WidgetTester tester) {
  bool yellow(Widget w) => switch (w) {
    DecoratedBox(decoration: BoxDecoration(:final color)) || DecoratedBox(decoration: ShapeDecoration(:final color)) => color == Valeurs.couleurJaune,
    ColoredBox(:final color) => color == Valeurs.couleurJaune,
    Material(:final color) => color == Valeurs.couleurJaune,
    _ => false,
  };
  return [
    for (final box in find.byWidgetPredicate(yellow).evaluate())
      tester.widget<Text>(find.descendant(of: find.byElementPredicate((e) => e == box), matching: find.byType(Text)).first).data,
  ];
}

void main() {
  setUpAll(loadAppFonts);

  for (final (location, user) in _pages) {
    final who = user == _paymentsAdmin ? 'an admin' : 'a guide';
    for (final (name, size) in [('a 390 px phone', phone), ('a tablet', tablet), ('desktop', desktop)]) {
      testWidgets('$location, for $who on $name: no decor, the texts of the scale, the yellow for what waits', (tester) async {
        await _onPage(tester, location, user, size, () async {
          expect(find.byType(Scene), findsNothing);
          expect(find.byType(Ticket), findsNothing);
          expect(find.byType(PriceOval), findsNothing);
          expect(find.byType(CallToActionButton), findsNothing);
          expect(_wordsInYellow(tester).toSet().difference({'À confirmer', 'À reverser'}), isEmpty);
          _expectTextsOfTheDesignSystem();
          expectNoOverflow(tester);
        });
      });
    }

    for (final (name, size) in [('at 390 px', const Size(390, 9000)), ('on desktop', const Size(1440, 9000))]) {
      testWidgets('$location, for $who: $name, a text twice as large is twice as large, and reads whole', (tester) async {
        await atTwiceTheText(
          tester,
          () => _onPage(tester, location, user, size, () async {
            expect(shrunkTexts(tester), isEmpty);
            expect(unreadableTexts(tester), isEmpty);
            expectNoOverflow(tester);
          }),
        );
      });
    }

    for (final (name, size) in [('on a phone', const Size(390, 9000)), ('on desktop', const Size(1440, 9000))]) {
      testWidgets('$location, for $who $name: every target is 44 px at least, and has a name', (tester) async {
        final semantics = tester.ensureSemantics();
        await _onPage(tester, location, user, size, () async {
          await expectLater(tester, meetsGuideline(const MinimumTapTargetGuideline(size: Size(44, 44), link: 'https://www.w3.org/TR/WCAG22/#target-size-minimum')));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        });
        semantics.dispose();
      });
    }
  }

  for (final (name, size) in [('on a phone', phone), ('on desktop', desktop)]) {
    testWidgets('the feuille de balade $name: no cover photo, the figures in a line of text, one yellow status', (tester) async {
      final maps = FakeUrlLauncher.install();
      await _onPage(tester, '/admin/balade/1', _paymentsAdmin, size, () async {
        expect(find.byWidgetPredicate((w) => w is DecoratedBox && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).image != null), findsNothing);
        expect(tester.widget<Text>(find.text('Sortie champignons')).style?.fontFamily, Valeurs.policeTitre);
        for (final figure in ['2/10 places prises', '0/2 présents', '1 confirmée', '1 à confirmer', '1 annulée']) {
          expect(find.text(figure, findRichText: true), findsOneWidget, reason: figure);
        }
        expect(_wordsInYellow(tester), ['À confirmer']);

        await tester.tap(find.text('Parking de l\'étang').first);
        await tester.pump();
        expect(maps.launched.single, contains('google.com/maps'));
      });
    });
  }

  testWidgets('a status that can change is a button that says so', (tester) async {
    final semantics = tester.ensureSemantics();
    await _onPage(tester, '/admin/reservations', _paymentsAdmin, desktop, () async {
      expect(find.bySemanticsLabel('À confirmer, changer le statut'), findsOneWidget);
      expect(tester.getSize(find.ancestor(of: find.text('Annulée'), matching: find.byType(ReservationStatusBadge))).height, Valeurs.pageCible);
    });
    semantics.dispose();
  });

  testWidgets('a table reads as a table: its name, its headings, its rows', (tester) async {
    final semantics = tester.ensureSemantics();
    await _onPage(tester, '/admin/reservations', _paymentsAdmin, desktop, () async {
      final roles = <SemanticsRole>[];
      bool visit(SemanticsNode node) {
        roles.add(node.getSemanticsData().role);
        node.visitChildren(visit);
        return true;
      }

      visit(tester.getSemantics(find.bySemanticsLabel('4 réservations').first));
      visit(tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode ?? tester.getSemantics(find.byType(ManagementTable)));
      expect(roles.where((r) => r == SemanticsRole.row), hasLength(5));
      expect(roles.where((r) => r == SemanticsRole.columnHeader), hasLength(6));
    });
    semantics.dispose();
  });

  testWidgets('the rows stay dense: a dozen reservations on a desktop screen', (tester) async {
    await _onPage(tester, '/admin/reservations', _paymentsAdmin, desktop, () async {
      final step = tester.getTopLeft(find.text('Claire Exemple')).dy - tester.getTopLeft(find.text('Nadia Exemple')).dy;
      expect(step, lessThanOrEqualTo(56));
    });
  });

  testWidgets('a long address reads whole in the table, at 13 px', (tester) async {
    const address = 'marie-antoinette.de-la-foret-domaniale@association-des-amis-de-la-nature.example';
    final api = _api()..reservations[0] = {..._reservations()[0], 'contact_email': address};
    for (final location in ['/admin/reservations', '/admin/balade/1']) {
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: location, user: _paymentsAdmin, size: desktop);
        expect(find.text(address), findsOneWidget);
        expect(shrunkTexts(tester, below: Valeurs.texte13), isEmpty, reason: location);
        expect(unreadableTexts(tester), isEmpty, reason: location);
        expectNoOverflow(tester);
      });
    }
  });

  testWidgets('with a text twice as large on desktop, one still sorts the reservations and acts on several', (tester) async {
    await atTwiceTheText(
      tester,
      () => _onPage(tester, '/admin/reservations', _paymentsAdmin, desktop, () async {
        expect(find.text('Statut'), findsWidgets);
        await tester.tap(find.byKey(const ValueKey('select-all-reservations')));
        await tester.pumpAndSettle();
        expect(find.byWidgetPredicate((w) => w is Checkbox && w.value == true), findsNWidgets(5));
        expect(shrunkTexts(tester), isEmpty);
        expectNoOverflow(tester);
      }),
    );
  });

  testWidgets('the meeting point of a feuille de balade reads in ink', (tester) async {
    await _onPage(tester, '/admin/balade/1', _paymentsAdmin, phone, () async {
      expect(tester.widget<Text>(find.text('Parking de l\'étang').first).style?.color, Valeurs.couleurEncre);
    });
  });

  testWidgets('the menu is green, and the entry of the page is white', (tester) async {
    await _onPage(tester, '/admin/reservations', _paymentsAdmin, desktop, () async {
      final menu = find.byType(ManagementMenu);
      Color? wordColor(String label) => tester.widget<Text>(find.descendant(of: menu, matching: find.text(label))).style?.color;
      expect(wordColor('Réservations'), Valeurs.couleurVert);
      expect(wordColor('Balades'), Valeurs.couleurSurface);
    });
  });

  testWidgets('a row reached with the keyboard shows it, and opens', (tester) async {
    await _onPage(tester, '/admin/reservations', guide, phone, () async {
      for (var i = 0; i < 30 && find.text('Dates').evaluate().isEmpty; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        if (FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<ManagementRow>() == null) continue;
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
      }
      expect(find.text('Dates'), findsOneWidget, reason: 'the detail is open');
    });
  });
}
