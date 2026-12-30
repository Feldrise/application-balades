import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../management/management_app.dart';
import '../support/fonts.dart';
import '../support/keyboard.dart';
import '../support/large_text.dart';
import 'public_app.dart';

/// Sunday 29 November 2026: in 20 days, Saturday 19 December.
final _today = DateTime(2026, 11, 29, 8);

Ramble _ramble(int id, String title, {required int inDays, int? placesLeft = 8}) =>
    balade(id, inDays: inDays, title: title, placesLeft: placesLeft, location: 'Forêt de Paimpont').copyWith(
      estimatedDuration: const Duration(hours: 1, minutes: 30),
      prices: const [
        RamblePrice(label: 'Adulte', amount: 12),
        RamblePrice(label: 'Enfant', amount: 6),
      ],
    );

Future<void> _on(WidgetTester tester, String location, Size size, List<Ramble> Function() rambles, Future<void> Function() body) =>
    withClock(Clock.fixed(_today), () async {
      final api = FakeApi(rambles: rambles());
      await withFakeApi(api, () async {
        await pumpPublicApp(tester, api: api, location: location, size: size);
        await body();
        expectNoOverflow(tester);
      });
    });

/// What a screen reader says, in its order.
List<String> _spoken(WidgetTester tester) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal())
    if (node.label.isNotEmpty) node.label.replaceAll('\n', ' '),
];

void main() {
  setUpAll(loadAppFonts);

  for (final location in ['/', '/balades']) {
    for (final size in const [Size(390, 5000), Size(1280, 3000)]) {
      testWidgets('$location at ${size.width} px: a balade reads when, what, where, with whom, then how much', (tester) async {
        final semantics = tester.ensureSemantics();
        await _on(tester, location, size, () => [_ramble(1, 'Sortie champignons', inDays: 20, placesLeft: 3)], () async {
          final spoken = _spoken(tester);
          final from = spoken.indexOf('samedi 19 décembre');
          expect(from, isNonNegative, reason: '$spoken');
          expect(spoken.sublist(from, from + 7), [
            'samedi 19 décembre',
            '10h dure 1h30',
            'Sortie champignons',
            'Forêt de Paimpont',
            'Avec Vera Lemoine',
            'dès 6\u00a0€',
            'Plus que 3 places',
          ]);
        });
        semantics.dispose();
      });
    }
  }

  testWidgets('side by side, every part of a card is as high as the one of its neighbour', (tester) async {
    await _on(
      tester,
      '/balades',
      const Size(1280, 3000),
      () => [
        _ramble(1, 'Lichens', inDays: 20),
        _ramble(2, 'Reconnaître les arbres en hiver, à leurs bourgeons et à leur écorce', inDays: 21),
        // Another date for the first one, under its place and guide
        _ramble(3, 'Lichens', inDays: 22),
      ],
      () async {
        for (final words in ['10h', 'Forêt de Paimpont', 'Vera Lemoine', 'dès 6\u00a0€', '8 places']) {
          final tops = [for (final element in find.text(words).evaluate()) tester.getTopLeft(find.byWidget(element.widget)).dy];
          expect(tops, hasLength(greaterThanOrEqualTo(2)), reason: words);
          expect(tops[0], closeTo(tops[1], 0.01), reason: words);
        }
      },
    );
  });

  testWidgets('side by side, a place on two lines or missing leaves the guides level', (tester) async {
    const long = 'Forêt domaniale de Rennes, parking de la maison forestière';
    await _on(
      tester,
      '/balades',
      const Size(1280, 3000),
      () => [_ramble(1, 'Lichens', inDays: 20).copyWith(location: 'Concoret'), _ramble(2, 'Mousses', inDays: 21).copyWith(location: long)],
      () async {
        expect(tester.getSize(find.text(long)).height, greaterThan(tester.getSize(find.text('Concoret')).height * 1.5));
        for (final words in ['Vera Lemoine', '8 places']) {
          final tops = [for (final element in find.text(words).evaluate()) tester.getTopLeft(find.byWidget(element.widget)).dy];
          expect(tops, hasLength(2), reason: words);
          expect(tops[0], closeTo(tops[1], 0.01), reason: words);
        }
      },
    );
    await _on(
      tester,
      '/balades',
      const Size(1280, 3000),
      () => [_ramble(1, 'Lichens', inDays: 20).copyWith(location: null), _ramble(2, 'Mousses', inDays: 21)],
      () async {
        final tops = [for (final element in find.text('Vera Lemoine').evaluate()) tester.getTopLeft(find.byWidget(element.widget)).dy];
        expect(tops, hasLength(2));
        expect(tops[0], closeTo(tops[1], 0.01));
      },
    );
  });

  testWidgets('the whole card opens the balade, and another date its own page', (tester) async {
    List<Ramble> dates() => [_ramble(1, 'Lichens', inDays: 20), _ramble(2, 'Lichens', inDays: 22)];
    // On the picture, without a word: on the left, above the date
    await _on(tester, '/balades', const Size(390, 3000), dates, () async {
      await tester.tapAt(Offset(60, tester.getTopLeft(find.text('10h')).dy - 60));
      await tester.pumpAndSettle();
      expect(currentLocation(tester), '/balades/1');
    });
    await _on(tester, '/balades', phone, dates, () async {
      await tabTo(tester, 'Lichens');
      expect((await tabThrough(tester, 1)).single, contains('lundi 21 décembre'), reason: 'the other date is a stop of its own');
      expect(ringShows(), isTrue);
    });
  });

  test('the large day of a card is written in lining figures', () {
    double width(List<FontFeature> features) => (TextPainter(
      text: TextSpan(
        text: '11',
        style: TextStyle(fontFamily: 'Zilla Slab', fontWeight: FontWeight.w700, fontSize: 46, fontFeatures: features),
      ),
      textDirection: TextDirection.ltr,
    )..layout()).width;
    // The font only knows them for the letters unless told otherwise, and a day stands alone
    expect(width(const [FontFeature.liningFigures()]), isNot(closeTo(width(const []), 0.01)));
  });

  testWidgets('a balade without a picture, or whose picture does not load, shows a character in its place', (tester) async {
    await _on(
      tester,
      '/balades',
      const Size(390, 5000),
      () => [_ramble(1, 'Sans photo', inDays: 20), _ramble(2, 'Photo perdue', inDays: 21).copyWith(coverImage: 'perdue.jpg')],
      () async {
        final characters = find.byWidgetPredicate(
          (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName.contains('personnages/loupe'),
        );
        expect(characters, findsNWidgets(2));
      },
    );
  });

  for (final size in const [Size(320, 9000), Size(390, 9000), Size(1280, 9000)]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('at ${size.width} px, with a text $scale times as large, a card is whole', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        List<Ramble> rambles() => [
          _ramble(1, 'Reconnaître les champignons extraordinairement méconnus', inDays: 20, placesLeft: 0),
          _ramble(2, 'Lichens', inDays: 21, placesLeft: 3),
          _ramble(3, 'Lichens', inDays: 24, placesLeft: 0),
        ];
        for (final location in ['/', '/balades']) {
          await _on(tester, location, size, rambles, () async {
            expect(unreadableTexts(tester), isEmpty);
            expect(shrunkTexts(tester, drawings: {GuidePhoto}), isEmpty);
          });
        }
      });
    }
  }
}
