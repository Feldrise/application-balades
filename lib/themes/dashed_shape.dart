import 'package:flutter/material.dart';

/// Draws [path] in dashes with [paint].
void drawDashes(Canvas canvas, Path path, Paint paint, {double dash = 6, double gap = 4}) {
  for (final metric in path.computeMetrics()) {
    for (var start = 0.0; start < metric.length; start += dash + gap) {
      canvas.drawPath(metric.extractPath(start, start + dash), paint);
    }
  }
}

/// A rounded rectangle outlined in dashes: what cannot be used for now, or a day where everything is full.
class DashedRectangleBorder extends OutlinedBorder {
  const DashedRectangleBorder({super.side, this.borderRadius = BorderRadius.zero});

  final BorderRadius borderRadius;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(borderRadius.toRRect(rect).deflate(side.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addRRect(borderRadius.toRRect(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    drawDashes(canvas, Path()..addRRect(borderRadius.toRRect(rect).deflate(side.width / 2)), side.toPaint());
  }

  @override
  DashedRectangleBorder copyWith({BorderSide? side, BorderRadius? borderRadius}) =>
      DashedRectangleBorder(side: side ?? this.side, borderRadius: borderRadius ?? this.borderRadius);

  @override
  ShapeBorder scale(double t) => DashedRectangleBorder(side: side.scale(t), borderRadius: borderRadius * t);
}

/// A circle outlined in dashes: a counter at its limit.
class DashedCircleBorder extends OutlinedBorder {
  const DashedCircleBorder({super.side});

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(side.width);

  Rect _circle(Rect rect) => Rect.fromCircle(center: rect.center, radius: rect.shortestSide / 2);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path()..addOval(_circle(rect).deflate(side.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) => Path()..addOval(_circle(rect));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;
    drawDashes(canvas, Path()..addOval(_circle(rect).deflate(side.width / 2)), side.toPaint());
  }

  @override
  DashedCircleBorder copyWith({BorderSide? side}) => DashedCircleBorder(side: side ?? this.side);

  @override
  ShapeBorder scale(double t) => DashedCircleBorder(side: side.scale(t));
}
