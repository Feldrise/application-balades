import 'package:flutter/material.dart' show CircleAvatar;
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

/// The texts painted smaller than their style and the size asked by the device say: held back under the setting, or shrunk
/// to fit. [below] also gives the ones that end up under this many pixels. The icons do not follow the text, and a
/// drawing inside one of [drawings], or an initial in an avatar, is an image.
Set<String> shrunkTexts(WidgetTester tester, {double below = 0, Set<Type> drawings = const {}}) {
  final asked = tester.platformDispatcher.textScaleFactor;
  final found = <String>{};
  for (final element in find.byType(RichText).evaluate()) {
    var drawn = false;
    element.visitAncestorElements((ancestor) {
      drawn = drawings.contains(ancestor.widget.runtimeType) || ancestor.widget is CircleAvatar;
      return !drawn;
    });
    final paragraph = element.renderObject! as RenderParagraph;
    if (drawn || !paragraph.hasSize || paragraph.text.toPlainText().trim().isEmpty) continue;
    final painted = paragraph.getTransformTo(null).getColumn(0).length;
    void check(InlineSpan span, TextStyle inherited) {
      if (span is! TextSpan) return;
      final style = inherited.merge(span.style);
      if (span.text?.trim().isNotEmpty == true && !const {'Lucide', 'MaterialIcons'}.contains(style.fontFamily)) {
        final size = paragraph.textScaler.scale(style.fontSize!) * painted;
        if (size < style.fontSize! * asked - 0.01 || size < below) found.add('${size.toStringAsFixed(1)} px: ${span.text}');
      }
      for (final child in span.children ?? const <InlineSpan>[]) {
        check(child, style);
      }
    }

    check(paragraph.text, const TextStyle(fontSize: 14));
  }
  return found;
}
