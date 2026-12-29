import 'package:balade/core/widgets/focus_ring.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The words of the control the keyboard is on: its texts, the name of its field or its tooltip.
String focusedWords() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return '';
  var words = '';
  void visit(Element element) {
    if (element.widget case final RichText text) words += '${text.text.toPlainText()} ';
    element.visitChildren(visit);
  }

  if (context.findAncestorWidgetOfExactType<TextField>() case final TextField field) {
    var name = '';
    context.visitAncestorElements((element) {
      if (element.widget case Semantics(properties: SemanticsProperties(:final label?)) when label.isNotEmpty) {
        name = label;
        return false;
      }
      return true;
    });
    return 'champ ${name.isEmpty ? field.decoration?.hintText ?? '' : name}';
  }
  (context as Element).visitChildren(visit);
  final tooltip = context.findAncestorWidgetOfExactType<Tooltip>()?.message;
  return [words.trim(), ?tooltip].where((part) => part.isNotEmpty).join(' ');
}

/// Presses Tab [times] times, or Shift+Tab [backwards], and gives the words of each stop.
Future<List<String>> tabThrough(WidgetTester tester, int times, {bool backwards = false}) async {
  final stops = <String>[];
  for (var i = 0; i < times; i++) {
    if (backwards) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    if (backwards) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    stops.add(focusedWords());
  }
  return stops;
}

/// The place of the first stop holding [words] in [stops], -1 without any.
int stopOf(List<String> stops, String words) => stops.indexWhere((stop) => stop.contains(words));

/// Whether a [FocusRing] draws its ring around the control the keyboard is on.
bool ringShows() {
  var shows = false;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((element) {
    if (element.widget case CustomPaint(:final foregroundPainter?) when element.findAncestorWidgetOfExactType<FocusRing>() != null) {
      shows = '${foregroundPainter.runtimeType}'.contains('Ring');
    }
    return !shows && element.widget is! Scaffold;
  });
  return shows;
}

/// Presses Tab until the keyboard is on the control saying [words].
Future<void> tabTo(WidgetTester tester, String words, {int most = 40}) async {
  for (var i = 0; i < most; i++) {
    if ((await tabThrough(tester, 1)).single.contains(words)) return;
  }
  fail('« $words » not reached in $most stops');
}
