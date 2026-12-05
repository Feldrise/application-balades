import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// A full-bleed cream band edged with shadow green dashes, like a ticket: the gift voucher band of the home page and
/// the form of the gift voucher page.
class TicketBand extends StatelessWidget {
  const TicketBand({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Charte.cream,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(padding: EdgeInsets.only(top: 14), child: DashedLine()),
          child,
          const Padding(padding: EdgeInsets.only(bottom: 14), child: DashedLine()),
        ],
      ),
    );
  }
}

/// A horizontal line of dashes, as wide as it may be.
class DashedLine extends StatelessWidget {
  const DashedLine({super.key, this.color = Charte.shadowGreen});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: CustomPaint(painter: _DashesPainter(color: color, vertical: false)),
    );
  }
}

/// A vertical line of dashes, as high as it may be.
class VerticalDashedLine extends StatelessWidget {
  const VerticalDashedLine({super.key, this.color = Charte.shadowGreen});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 2,
      height: double.infinity,
      child: CustomPaint(painter: _DashesPainter(color: color, vertical: true)),
    );
  }
}

class _DashesPainter extends CustomPainter {
  const _DashesPainter({required this.color, required this.vertical});

  final Color color;
  final bool vertical;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = vertical ? size.width : size.height;
    final length = vertical ? size.height : size.width;
    for (var start = 0.0; start < length; start += 14) {
      final end = (start + 8).clamp(0.0, length);
      if (vertical) {
        canvas.drawLine(Offset(size.width / 2, start), Offset(size.width / 2, end), paint);
      } else {
        canvas.drawLine(Offset(start, size.height / 2), Offset(end, size.height / 2), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashesPainter oldDelegate) => oldDelegate.color != color || oldDelegate.vertical != vertical;
}

/// « À OFFRIR » in red on white, askew, as on the gift voucher.
class GiftSticker extends StatelessWidget {
  const GiftSticker({super.key, this.label = 'À OFFRIR', this.fontSize = 19, this.angle = -0.05});

  final String label;
  final double fontSize;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        color: Charte.surface,
        child: Text(
          label,
          style: TextStyle(fontFamily: Charte.lato, fontSize: fontSize, fontWeight: FontWeight.w900, color: Charte.giftRed, height: 1.1),
        ),
      ),
    );
  }
}

/// « la date », highlighted in yellow in a title.
TextSpan highlighted(String text, TextStyle? style) => TextSpan(
  text: text,
  style: style?.copyWith(background: Paint()..color = Charte.yellow),
);

/// An underlined shadow green link followed by an arrow: « Tout le programme → ».
class ArrowLink extends StatelessWidget {
  const ArrowLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // A 48 px target, the link centred in it
    return FocusRing(
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    color: Charte.shadowGreen,
                    decoration: TextDecoration.underline,
                    decorationColor: Charte.shadowGreen,
                    decorationThickness: 1.5,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward, size: 18, color: Charte.shadowGreen),
            ],
          ),
        ),
      ),
    );
  }
}
