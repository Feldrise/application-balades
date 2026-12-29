import 'dart:io';

import 'package:balade/core/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';

void main() {
  test('nothing turns in the app but its own loading', () {
    final bare = RegExp(r'\b(Circular|Linear|Refresh|Cupertino\w*)(ProgressIndicator|ActivityIndicator)\b');
    final found = [
      for (final file in Directory('lib').listSync(recursive: true).whereType<File>())
        if (file.path.endsWith('.dart') && !file.path.endsWith('core/widgets/loading.dart') && bare.hasMatch(file.readAsStringSync())) file.path,
    ];
    expect(found, isEmpty, reason: 'show Loading instead, that stands still when the device asks for fewer animations');
  });

  for (final loading in const [Loading(), Loading.small()]) {
    testWidgets('a loading of ${loading.size ?? 'full'} size turns, or stands still when the device asks for it; it always has a name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(home: Center(child: loading)));
      expect(find.bySemanticsLabel('Chargement'), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);

      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      expect(find.bySemanticsLabel('Chargement'), findsOneWidget);
      semantics.dispose();
    });
  }

  testWidgets('a page of the Espace guide on its way stands still too', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final api = FakeApi(unanswered: [RegExp(r'/rambles')]);
    // Never settles while something turns
    await withFakeApi(api, () => pumpManagementApp(tester, api: api, location: '/admin', user: admin, size: phone));
    expect(find.byType(Loading), findsOneWidget);
  });
}
