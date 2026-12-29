import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../management/management_app.dart';
import 'public_app.dart';

/// The title the browser shows in its tab for the page on screen: the last [PageTitle] built.
String _documentTitle(WidgetTester tester) => tester.widgetList<PageTitle>(find.byType(PageTitle)).last.title;

/// Whether the [FocusRing] around [finder] draws its ring.
bool _ringShows(WidgetTester tester, Finder finder) {
  final ring = find.ancestor(of: finder, matching: find.byType(FocusRing)).first;
  final paint = tester.widget<CustomPaint>(find.descendant(of: ring, matching: find.byType(CustomPaint)).first);
  return paint.foregroundPainter != null;
}

void main() {
  testWidgets('each page names itself in the browser tab, the home page with the name of the site alone', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/', size: desktop);
      expect(_documentTitle(tester), 'Balade EcoLogique');

      await pumpPublicApp(tester, api: api, location: '/connexion', size: desktop);
      expect(_documentTitle(tester), 'Connexion · Balade EcoLogique');

      await pumpPublicApp(tester, api: api, location: '/nulle-part', size: desktop);
      expect(_documentTitle(tester), 'Page introuvable · Balade EcoLogique');
    });
  });

  testWidgets('back from a balade, the tab names the programme again', (tester) async {
    final tabs = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemChrome.setApplicationSwitcherDescription') tabs.add((call.arguments as Map)['label'] as String);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades', size: desktop);
      final programme = tabs.last;
      expect(programme, endsWith(' · Balade EcoLogique'));

      await tester.tap(find.text('Sortie champignons').first);
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/balades/1');
      expect(tabs.last, 'Sortie champignons · Balade EcoLogique');

      GoRouter.of(tester.element(find.byType(Navigator).first)).pop();
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/balades');
      expect(tabs.last, programme);
    });
  });

  testWidgets('the title of a page is a heading for screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    final api = FakeApi();
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/nulle-part', size: phone);
      expect(tester.getSemantics(find.text('Cette page est introuvable')), isSemantics(label: 'Cette page est introuvable', isHeader: true));
    });
    semantics.dispose();
  });

  testWidgets('the search field of the catalogue keeps its name once typed in', (tester) async {
    final semantics = tester.ensureSemantics();
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/balades', size: desktop);
      await tester.enterText(find.byType(TextField).first, 'champignons');
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel(RegExp('Rechercher une balade')), findsOneWidget);
    });
    semantics.dispose();
  });

  testWidgets('the keyboard focus rings the yellow button, never after a touch', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/nulle-part', size: desktop);
      final button = find.widgetWithText(CallToActionButton, 'Voir les balades');
      final ink = find.descendant(of: button, matching: find.byType(InkWell));

      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTouch;
      Focus.of(tester.element(find.descendant(of: ink, matching: find.byType(Center)))).requestFocus();
      await tester.pump();
      expect(_ringShows(tester, ink), isFalse, reason: 'touch navigation');

      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      await tester.pump();
      expect(_ringShows(tester, ink), isTrue, reason: 'keyboard navigation');

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_ringShows(tester, ink), isFalse, reason: 'the focus moved on');
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
    });
  });

  testWidgets('the links of the footer and the back links are 48 px high targets', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      await pumpPublicApp(tester, api: api, location: '/', size: phone);
      for (final label in ['Les balades', 'Solde d\'un bon cadeau', 'Instagram']) {
        final link = find.ancestor(of: find.text(label).last, matching: find.byType(InkWell)).first;
        expect(tester.getSize(link).height, greaterThanOrEqualTo(48), reason: label);
      }
    });
  });

  testWidgets('with a large text on a small laptop, the public pages take the phone layout', (tester) async {
    final api = FakeApi(rambles: [balade(1, inDays: 10)]);
    await withFakeApi(api, () async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpPublicApp(tester, api: api, location: '/', size: const Size(1000, 800));
      expect(find.byTooltip('Menu'), findsOneWidget);
      expectNoOverflow(tester);
    });
  });
}
