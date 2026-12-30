import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The keyboard focus ring of the custom controls: a 3 px [color] outline drawn [gap] px outside [child] while the
/// focus is on it, or on the [InkWell] inside it, and only in keyboard navigation (never after a touch). Nothing
/// changes at rest.
///
/// Wrap the control from outside its clipping `Material`, so the ring is not cut off: `FocusRing(borderRadius:
/// BorderRadius.circular(Valeurs.coinBloc), child: Material(…, child: InkWell(…)))`. On the green of the footer, pass
/// `color: Valeurs.couleurSurface`.
class FocusRing extends StatefulWidget {
  const FocusRing({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(Valeurs.coinVignette)),
    this.color = Valeurs.couleurEncre,
    this.gap = 3,
    this.focused,
  });

  final Widget child;

  /// The corners of [child]; the ring follows them, [gap] px wider.
  final BorderRadius borderRadius;
  final Color color;
  final double gap;

  /// Whether to draw the ring, when only one of the controls inside [child] calls for it; null to follow them all.
  final bool? focused;

  /// The width of the ring.
  static const double width = 3;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<FocusRing> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode mode) {
    if (_focused && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final visible = (widget.focused ?? _focused) && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    return Focus(
      // Only listens: the focus stays on the control inside
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: CustomPaint(
        foregroundPainter: visible ? _RingPainter(color: widget.color, borderRadius: widget.borderRadius, gap: widget.gap) : null,
        child: widget.child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.color, required this.borderRadius, required this.gap});

  final Color color;
  final BorderRadius borderRadius;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final outset = gap + FocusRing.width / 2;
    final rect = (Offset.zero & size).inflate(outset);
    final radius = borderRadius.copyWith(
      topLeft: borderRadius.topLeft + Radius.circular(outset),
      topRight: borderRadius.topRight + Radius.circular(outset),
      bottomLeft: borderRadius.bottomLeft + Radius.circular(outset),
      bottomRight: borderRadius.bottomRight + Radius.circular(outset),
    );
    canvas.drawRRect(
      radius.toRRect(rect),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = FocusRing.width,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => oldDelegate.color != color || oldDelegate.borderRadius != borderRadius || oldDelegate.gap != gap;
}
