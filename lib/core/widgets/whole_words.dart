import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Words that never break in the middle: when the longest one of [child] is wider than the room, as « Réservations » in
/// a title with a large text on a phone, the whole text gets just small enough for it. Nothing changes otherwise.
class WholeWords extends SingleChildRenderObjectWidget {
  const WholeWords({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderWholeWords();
}

class _RenderWholeWords extends RenderProxyBox {
  /// How large the child is painted, 1 when its longest word fits.
  double _scale = 1;

  /// Its scale in a room [width] wide.
  double _scaleIn(double width) {
    if (child == null || !width.isFinite || width <= 0) return 1;
    final longest = child!.getMinIntrinsicWidth(double.infinity);
    if (longest <= width) return 1;
    // One pixel more: a browser breaks a word given exactly the width it measures
    return width / (longest + 1);
  }

  BoxConstraints _inside(BoxConstraints constraints, double scale) => scale == 1 ? constraints : constraints / scale;

  @override
  double computeMinIntrinsicHeight(double width) => _heightIn(width, (child, width) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _heightIn(width, (child, width) => child.getMaxIntrinsicHeight(width));

  double _heightIn(double width, double Function(RenderBox child, double width) height) {
    if (child == null) return 0;
    final scale = _scaleIn(width);
    return height(child!, width / scale) * scale;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    if (child == null) return constraints.smallest;
    final scale = _scaleIn(constraints.maxWidth);
    return constraints.constrain(child!.getDryLayout(_inside(constraints, scale)) * scale);
  }

  @override
  double? computeDryBaseline(BoxConstraints constraints, TextBaseline baseline) {
    final scale = _scaleIn(constraints.maxWidth);
    final inside = child?.getDryBaseline(_inside(constraints, scale), baseline);
    return inside == null ? null : inside * scale;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final inside = child?.getDistanceToActualBaseline(baseline);
    return inside == null ? null : inside * _scale;
  }

  @override
  void performLayout() {
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _scale = _scaleIn(constraints.maxWidth);
    child!.layout(_inside(constraints, _scale), parentUsesSize: true);
    size = constraints.constrain(child!.size * _scale);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) => transform.scaleByDouble(_scale, _scale, 1, 1);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => result.addWithPaintTransform(
    transform: Matrix4.diagonal3Values(_scale, _scale, 1),
    position: position,
    hitTest: (result, position) => super.hitTestChildren(result, position: position),
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_scale == 1) {
      layer = null;
      super.paint(context, offset);
    } else {
      layer = context.pushTransform(
        needsCompositing,
        offset,
        Matrix4.diagonal3Values(_scale, _scale, 1),
        super.paint,
        oldLayer: layer is TransformLayer ? layer! as TransformLayer : null,
      );
    }
  }
}
