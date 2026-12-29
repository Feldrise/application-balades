import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/word_breaks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fonts.dart';

/// [text] broken in a room of [letters], every letter as wide as the others.
List<String> _broken(String text, int letters) => breakWords(text, room: letters.toDouble(), widthOf: (piece) => piece.length.toDouble()).split('\n');

void main() {
  setUpAll(loadAppFonts);

  test('a word too long is cut between two syllables, with a hyphen', () {
    expect(_broken('Réservations', 9), ['Réserva-', 'tions']);
    expect(_broken('champignons', 8), ['champi-', 'gnons']);
    expect(_broken('Connexion', 7), ['Con-', 'nexion'], reason: 'never before an x');
    expect(_broken('Mes réservations', 9), ['Mes réserva-', 'tions'], reason: '« Mes » keeps its line, the lines of the text come after');
    expect(_broken('remarquables', 10), ['remar-', 'quables'], reason: 'the mute end stays with its syllable');
  });

  test('an address is cut at one of its marks, with nothing added', () {
    expect(_broken('contact@baladeecologique.com', 24), ['contact@baladeecologique', '.com']);
    expect(_broken('prenom.nom-compose@domaine.example', 20), ['prenom.nom-compose', '@domaine.example']);
    expect(_broken('https://exemple.fr/une/page', 20), ['https://exemple.fr/', 'une/page']);
    expect(_broken('abcdefghijklmnop@x.fr', 10), ['abcdefghij', 'klmnop@x', '.fr']);
  });

  test('a text whose words fit is left alone', () => expect(_broken('Sortie champignons en forêt', 11), ['Sortie champignons en forêt']));

  testWidgets('the words shown cut are said whole, and come back whole with the room', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<RenderParagraph> pump(double width) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: width,
              child: const CleanBreaks(child: Text('Réservations', style: TextStyle(fontFamily: 'Lato', fontSize: 40))),
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Réservations'), findsOneWidget);
      return tester.renderObject<RenderParagraph>(find.byType(RichText));
    }

    expect((await pump(200)).text.toPlainText(includeSemanticsLabels: false), 'Réserva-\ntions');
    expect((await pump(400)).text.toPlainText(includeSemanticsLabels: false), 'Réservations');
    semantics.dispose();
  });

  testWidgets('beside an icon, and in a room as high as its text, the cut words hold', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            child: IntrinsicHeight(
              child: CleanBreaks(
                child: Row(
                  children: [
                    const SizedBox(width: 40, height: 10),
                    Flexible(child: Text('Réservations', style: TextStyle(fontFamily: 'Lato', fontSize: 40))),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final text = tester.renderObject<RenderParagraph>(find.byType(RichText));
    expect(text.text.toPlainText(includeSemanticsLabels: false), contains('-\n'));
    expect(text.size.height, 96, reason: 'two lines of 48 px');
  });

  testWidgets('a word given just the width it asks for stays whole', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: IntrinsicWidth(
            child: CleanBreaks(child: Text('Balades', style: TextStyle(fontFamily: 'Lato', fontSize: 34))),
          ),
        ),
      ),
    );
    expect(tester.renderObject<RenderParagraph>(find.byType(RichText)).text.toPlainText(includeSemanticsLabels: false), 'Balades');
  });
}
