import 'dart:async';

import 'package:balade/core/widgets/loading.dart';
import 'package:balade/features/admin/design/design.dart';
import 'package:balade/features/authentication/data/models/authed_user/authed_user.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/users/models/user/user.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../public/public_app.dart';
import '../support/fonts.dart';
import '../support/large_text.dart';
import 'management_app.dart';

/// An admin with every place of the menu.
final _admin = AuthedUser(
  user: User(1, email: 'admin@example.com', roles: const ['admin'], permissions: [...admin.user.permissions, 'manage:payments']),
  token: 'admin-token',
);

FakeApi _api() => FakeApi(
  guides: const [vera],
  rambles: [
    balade(1, inDays: 3, title: 'À la découverte des champignons d\'hiver', location: 'Étang des Gayeulles, Rennes').copyWith(
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant (moins de 12 ans)', amount: 6),
      ],
    ),
  ],
  reservations: [
    for (final (i, status) in ['pending', 'confirmed', 'waiting_list', 'cancelled'].indexed)
      reservation(
        12 + i,
        status: status,
        participants: [participant(1 + i, 'Dominique', 'Inventée', isBooker: true)],
        ramble: {'title': 'À la découverte des champignons d\'hiver', 'date': '2027-01-09T13:00:00Z', 'location': 'Rennes'},
      ),
  ],
);

void main() {
  setUpAll(loadAppFonts);

  for (final (name, size) in [('on a phone', phone), ('on desktop', desktop)]) {
    for (final location in ['/admin', '/admin/reservations', '/admin/balade/1', '/admin/modifier-balade/1', '/admin/guides']) {
      testWidgets('with a text twice as large $name, $location cuts no word', (tester) async {
        final api = _api();
        await withFakeApi(
          api,
          () => atTwiceTheText(tester, () async {
            await pumpManagementApp(tester, api: api, location: location, user: _admin, size: size);
            // An address has no words to keep whole
            expect(unreadableTexts(tester).where((text) => !text.contains('https://')), isEmpty);
            expectNoOverflow(tester);
          }),
        );
      });
    }
  }

  // The menu and the panel of the balade leave the reservations much less room than the window has
  for (final (width, scale) in [(1024.0, 1.0), (1152.0, 1.0), (1152.0, 1.25), (1440.0, 1.5)]) {
    testWidgets('at ${width.round()} px and ${(scale * 100).round()} %, the reservations of a balade keep room for the names', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final api = _api();
      await withFakeApi(api, () async {
        await pumpManagementApp(tester, api: api, location: '/admin/balade/1', user: _admin, size: Size(width, 900));
        expect(unreadableTexts(tester), isEmpty);
        expectNoOverflow(tester);
        expect(tester.getSize(find.text('Dominique Inventée').first).width, greaterThan(100 * scale));
      });
    });
  }

  for (final location in ['/admin', '/admin/reservations', '/admin/guides']) {
    for (final (width, scale) in [(1024.0, 1.0), (1152.0, 1.25), (1360.0, 1.5)]) {
      testWidgets('at ${width.round()} px and ${(scale * 100).round()} %, $location keeps its table within its room', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final api = _api();
        await withFakeApi(api, () async {
          await pumpManagementApp(tester, api: api, location: location, user: _admin, size: Size(width, 900));
          // At the usual size, a long title ends with « … »
          if (scale > 1.1) expect(unreadableTexts(tester).where((text) => !text.contains('https://')), isEmpty);
          expectNoOverflow(tester);
        });
      });
    }
  }

  testWidgets('pulling a list refreshes it without a turning ring when the device asks for fewer animations', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final done = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ManagementScrollPage(header: const Text('Balades'), onRefresh: () => done.future, children: const [SizedBox(height: 200)]),
        ),
      ),
    );
    await tester.fling(find.text('Balades'), const Offset(0, 400), 1000);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(Loading), findsOneWidget);
    expect(tester.widget<CircularProgressIndicator>(find.byType(CircularProgressIndicator)).value, isNotNull);
    done.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Loading), findsNothing);
  });
}
