import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// « La Colline »: the curved edge between a picture or a flat colour and the colour that follows it. Three curves, in
/// fractions of the width and of the height, as the design system draws them.
enum Hill {
  /// Under the top of a page: a hump on the left, a hollow on the right where the scene stands.
  page([0, .625], [.15, .0625, .3167, .125, .5, .45], [.6833, .775, .8417, .825, 1, .275]),

  /// Under a picture; the two alternate, so that neighbours do not repeat each other.
  rising([0, .6], [.1833, 0, .35, .75, .575, .425], [.8, .1, .8917, .1, 1, .45]),
  falling([0, .3], [.2083, .875, .3917, .15, .6083, .45], [.825, .75, .9167, .825, 1, .5]);

  const Hill(this._start, this._first, this._second);

  final List<double> _start;
  final List<double> _first;
  final List<double> _second;

  /// What is above the hill standing in [box], from [top]. The colour of the hill goes behind it, so that no line shows
  /// between the hill and what follows.
  Path above(Rect box, {double top = 0}) => _closedAt(top, box);

  /// The hill standing in [box] and its flat colour, down to [bottom]: one that has something behind it.
  Path below(Rect box, {required double bottom}) => _closedAt(bottom, box);

  Path _closedAt(double end, Rect box) {
    double x(double fraction) => box.left + fraction * box.width;
    double y(double fraction) => box.top + fraction * box.height;
    final path = Path()
      ..moveTo(box.left, end)
      ..lineTo(x(_start[0]), y(_start[1]));
    for (final c in [_first, _second]) {
      path.cubicTo(x(c[0]), y(c[1]), x(c[2]), y(c[3]), x(c[4]), y(c[5]));
    }
    return path
      ..lineTo(box.right, end)
      ..close();
  }
}

/// Cuts the bottom of its child along [hill], [height] px high and going [below] px under it.
class HillClipper extends CustomClipper<Path> {
  const HillClipper(this.hill, {required this.height, this.below = 0});

  final Hill hill;
  final double height;
  final double below;

  @override
  Path getClip(Size size) => hill.above(Rect.fromLTWH(0, size.height + below - height, size.width, height));

  @override
  bool shouldReclip(HillClipper oldClipper) => oldClipper.hill != hill || oldClipper.height != height || oldClipper.below != below;
}

/// The top of the pages that show something: [child] on the grid, on flat mint closed by a hill, then the room before
/// what follows. Everything on it is written in ink. Never on a form, « Mes réservations » or the Espace guide.
class PageTop extends StatelessWidget {
  const PageTop({super.key, required this.child});

  /// Ends on the hill: a scene stands on it, a text keeps [clearance] under it.
  final Widget child;

  /// The height of the hill, 4 % of the width of the screen.
  static double hillOf(BuildContext context) => (MediaQuery.sizeOf(context).width * 0.04).clamp(36.0, 96.0);

  /// The room a text keeps above the end of the top, for the hill not to cross it.
  static double clearance(BuildContext context) => Valeurs.espace24 + hillOf(context);

  @override
  Widget build(BuildContext context) {
    final hill = hillOf(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Valeurs.espace32),
      child: CustomPaint(
        painter: _TopPainter(hill),
        child: Padding(
          padding: EdgeInsets.only(bottom: 0.1 * hill),
          child: PublicGrid(child: child),
        ),
      ),
    );
  }
}

class _TopPainter extends CustomPainter {
  const _TopPainter(this.hill);

  final double hill;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawPath(Hill.page.above(Rect.fromLTWH(0, size.height - 0.8 * hill, size.width, hill)), Paint()..color = Valeurs.couleurMenthe);

  @override
  bool shouldRepaint(_TopPainter oldDelegate) => oldDelegate.hill != hill;
}
