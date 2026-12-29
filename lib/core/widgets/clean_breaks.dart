import 'package:balade/core/widgets/word_breaks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Cuts cleanly the words of the text in [child] that are wider than the room, always at the size asked: see
/// [breakWords]. A screen reader and a copy keep the words whole. [child] holds a single text, alone or beside an icon.
class CleanBreaks extends SingleChildRenderObjectWidget {
  const CleanBreaks({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCleanBreaks();

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => renderObject.markNeedsLayout();
}

class _RenderCleanBreaks extends RenderProxyBox {
  /// The text as written, and as last shown with its cuts.
  InlineSpan? _written;
  InlineSpan? _shown;

  /// The only text inside, icons aside; null when there are several, or when it is made of several styles.
  RenderParagraph? get _paragraph {
    final found = <RenderParagraph>[];
    void visit(RenderObject object) {
      if (object is! RenderParagraph) return object.visitChildren(visit);
      final span = object.text;
      if (span is! TextSpan || span.style?.fontFamily != 'Lucide') found.add(object);
    }

    if (child != null) visit(child!);
    if (found.length != 1) return null;
    final span = found.single.text;
    return span is TextSpan && span.text != null && (span.children?.isEmpty ?? true) ? found.single : null;
  }

  TextSpan _writtenIn(RenderParagraph paragraph) => (paragraph.text == _shown ? _written! : paragraph.text) as TextSpan;

  T _painted<T>(RenderParagraph paragraph, InlineSpan text, double width, T Function(TextPainter painter) read) {
    final painter = TextPainter(
      text: text,
      textAlign: paragraph.textAlign,
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
      maxLines: paragraph.maxLines,
      ellipsis: paragraph.overflow == TextOverflow.ellipsis ? '\u2026' : null,
      locale: paragraph.locale,
      strutStyle: paragraph.strutStyle,
      textWidthBasis: paragraph.textWidthBasis,
      textHeightBehavior: paragraph.textHeightBehavior,
    )..layout(maxWidth: width);
    final value = read(painter);
    painter.dispose();
    return value;
  }

  /// The width of what stands beside the text.
  double _beside(RenderParagraph paragraph) => child!.getMaxIntrinsicWidth(double.infinity) - paragraph.getMaxIntrinsicWidth(double.infinity);

  /// The text to show in a room [width] wide.
  TextSpan _textIn(RenderParagraph paragraph, double width) {
    final written = _writtenIn(paragraph);
    final room = width - _beside(paragraph);
    if (!room.isFinite || room <= 0 || _painted(paragraph, written, double.infinity, (painter) => painter.minIntrinsicWidth) <= room + 0.01) return written;
    double widthOf(String piece) => _painted(paragraph, TextSpan(text: piece, style: written.style), double.infinity, (painter) => painter.width);
    // One pixel less: a browser breaks a piece given exactly the width it measures
    final broken = breakWords(written.text!, room: room - 1, widthOf: widthOf);
    return broken == written.text ? written : TextSpan(text: broken, style: written.style, semanticsLabel: written.semanticsLabel ?? written.text);
  }

  double _writtenWidth(double Function(TextPainter painter) read, double otherwise) {
    final paragraph = _paragraph;
    return paragraph == null ? otherwise : _beside(paragraph) + _painted(paragraph, _writtenIn(paragraph), double.infinity, read);
  }

  double _heightIn(double width, double otherwise) {
    final paragraph = width.isFinite ? _paragraph : null;
    if (paragraph == null) return otherwise;
    final height = _painted(paragraph, _textIn(paragraph, width), width - _beside(paragraph), (painter) => painter.height);
    return height > otherwise ? height : otherwise;
  }

  // What the text asks for is what it asks for as written, whatever its cuts at the last layout
  @override
  double computeMinIntrinsicWidth(double height) => _writtenWidth((painter) => painter.minIntrinsicWidth, super.computeMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) => _writtenWidth((painter) => painter.maxIntrinsicWidth, super.computeMaxIntrinsicWidth(height));

  @override
  double computeMinIntrinsicHeight(double width) => _heightIn(width, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _heightIn(width, super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final inside = super.computeDryLayout(constraints);
    return constraints.constrain(Size(inside.width, _heightIn(constraints.maxWidth, inside.height)));
  }

  @override
  void performLayout() {
    final paragraph = _paragraph;
    if (paragraph != null) {
      final written = _writtenIn(paragraph);
      final shown = _textIn(paragraph, constraints.maxWidth);
      _written = written;
      _shown = shown;
      if (paragraph.text != shown) invokeLayoutCallback<BoxConstraints>((_) => paragraph.text = shown);
    }
    super.performLayout();
  }
}
