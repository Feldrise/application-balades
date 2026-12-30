import 'package:balade/themes/dashed_shape.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// What is booked, always in the same order: the [top] with the date first, then behind the perforation and its two
/// notches a [stub] with the tariffs, the total and the action. Only for what is booked.
class Ticket extends StatelessWidget {
  const Ticket({super.key, required this.top, required this.stub});

  final Widget top;
  final Widget stub;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      CustomPaint(
        painter: const _HalfPainter(top: true),
        child: Padding(padding: const EdgeInsets.all(Valeurs.espace24), child: top),
      ),
      CustomPaint(
        painter: const _HalfPainter(top: false),
        child: Padding(padding: const EdgeInsets.all(Valeurs.espace24), child: stub),
      ),
    ],
  );
}

/// A half of the ticket, the notches cut out of the corners where the halves meet; the lower one draws the perforation.
class _HalfPainter extends CustomPainter {
  const _HalfPainter({required this.top});

  final bool top;

  static const _notch = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    const corner = Radius.circular(Valeurs.coinBloc);
    final joint = top ? size.height : 0.0;
    // The upper half goes half a pixel too far, under the lower one, so that no line shows between them
    final half = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTRB(0, 0, size.width, size.height + (top ? 0.5 : 0)),
          topLeft: top ? corner : Radius.zero,
          topRight: top ? corner : Radius.zero,
          bottomLeft: top ? Radius.zero : corner,
          bottomRight: top ? Radius.zero : corner,
        ),
      );
    final notches = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, joint), radius: _notch))
      ..addOval(Rect.fromCircle(center: Offset(size.width, joint), radius: _notch));
    canvas.drawPath(Path.combine(PathOperation.difference, half, notches), Paint()..color = Valeurs.couleurVanille);
    if (top) return;
    drawDashes(
      canvas,
      Path()
        ..moveTo(Valeurs.espace24, 0)
        ..lineTo(size.width - Valeurs.espace24, 0),
      Paint()
        ..color = Valeurs.couleurAvertissement
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_HalfPainter oldDelegate) => oldDelegate.top != top;
}

/// The date of a [Ticket], in title, the first thing read on it.
class TicketDate extends StatelessWidget {
  const TicketDate(this.date, {super.key});

  final String date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Valeurs.espace8),
    child: Semantics(header: true, headingLevel: 2, child: Text(date, style: Theme.of(context).textTheme.headlineMedium)),
  );
}

/// A label and its amount on one line, both in ink; [strong] for a total.
class AmountLine extends StatelessWidget {
  const AmountLine({super.key, required this.label, required this.amount, this.strong = false});

  final String label;
  final String amount;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: strong ? text.titleMedium : text.bodyMedium)),
          const SizedBox(width: Valeurs.espace16),
          Text(amount, style: text.titleMedium),
        ],
      ),
    );
  }
}
