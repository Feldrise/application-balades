import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs [body] with the text of the device twice as large.
Future<void> atTwiceTheText(WidgetTester tester, Future<void> Function() body) async {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await body();
}

/// The texts of the screen that do not read whole: a word broken in the middle, or words left out for want of room.
/// What a person typed in a field scrolls inside it, and does not count. Needs the fonts of the app.
Set<String> unreadableTexts(WidgetTester tester) {
  final found = <String>{};
  for (final element in find.byType(RichText).evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    final words = paragraph.text.toPlainText();
    if (words.trim().isEmpty || !paragraph.hasSize) continue;
    if (paragraph.didExceedMaxLines) {
      found.add('left out: $words');
    } else if (paragraph.getMinIntrinsicWidth(double.infinity) > paragraph.size.width + 0.5) {
      found.add('broken: $words');
    }
  }
  return found;
}
