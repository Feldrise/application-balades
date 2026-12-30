import 'package:balade/core/widgets/app_logo.dart';
import 'package:balade/features/navigation/public/scene.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:balade/themes/dashed_shape.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

/// « Pour Léa, de la part de Victor », « Pour Léa », « De la part de Victor », or nothing.
String voucherFromLine({required String beneficiary, required String buyer}) {
  final to = beneficiary.trim(), from = buyer.trim();
  if (to.isEmpty) return from.isEmpty ? '' : 'De la part de $from';
  return from.isEmpty ? 'Pour $to' : 'Pour $to, de la part de $from';
}

/// The end of validity of a voucher bought today: 12 months.
String voucherValidity() {
  final today = clock.now();
  return DateFormat('d MMMM y', 'fr').format(DateTime(today.year + 1, today.month, today.day));
}

/// The preview of a gift voucher, drawn like the PDF: outlined in green, the logo, « Bon cadeau », who it is for and
/// from, the message, then the code to type, the only yellow, and a scene cut by the perforation; on the stub, the
/// amount in the oval, repeated in ink with the end of validity. Everything follows its width. With long names or a
/// long message, the title and the scene shrink: nothing is cut. An image for screen readers: the same words are read in
/// the form beside it.
class VoucherPreview extends StatelessWidget {
  const VoucherPreview({super.key, required this.amount, this.fromLine = '', this.message = '', this.faded = false});

  /// In whole euros.
  final int amount;
  final String fromLine;
  final String message;

  /// The amount is not chosen yet: the stub is faded.
  final bool faded;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: 'Aperçu du bon cadeau',
    excludeSemantics: true,
    // Drawn to scale, like an image: the size of the text asked by the device is for the form
    child: MediaQuery.withNoTextScaling(
      child: LayoutBuilder(
        builder: (context, constraints) => _Voucher(preview: this, unit: constraints.maxWidth / 100),
      ),
    ),
  );
}

class _Voucher extends StatelessWidget {
  const _Voucher({required this.preview, required this.unit});

  final VoucherPreview preview;

  /// A hundredth of the width.
  final double unit;

  static const _stub = 27.0, _left = 4.4, _right = 4.0;

  TextStyle _ink(double size, {FontWeight weight = FontWeight.w400}) =>
      TextStyle(fontFamily: Valeurs.policeTexte, fontSize: size * unit, fontWeight: weight, height: 1.35, color: Valeurs.couleurEncre);

  int _lines(String text, TextStyle style, double width) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width * unit);
    final lines = painter.computeLineMetrics().length;
    painter.dispose();
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    final line = preview.fromLine;
    var words = preview.message.trim();
    const face = 100 - _stub - _left - _right;
    final long = _lines(line, _ink(3), face) > 1 || _lines('« $words »', _ink(2.5), 42) > 3;
    // Too many line breaks would push the code out of the voucher: back to a paragraph
    if (long) words = words.replaceAll(RegExp(r'\s+'), ' ');

    final (title, to, text, scene) = long ? (6.4, 2.3, 1.95, 15.0) : (10.6, 3.0, 2.5, 30.0);
    final character = scene * 0.42;
    const characterLeft = 44.5;
    final radius = BorderRadius.circular(3.4 * unit);

    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: Valeurs.couleurVert, width: (0.55 * unit).clamp(3, 4)),
      ),
      decoration: BoxDecoration(color: Valeurs.couleurSurface, borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRect(
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    // Half hidden behind the perforation, it takes no room from the words
                    Positioned(
                      left: (characterLeft + character * Pose.dos.ratio + 1.6) * unit,
                      bottom: 0,
                      child: Transform.flip(
                        flipX: true,
                        child: Image.asset(Living.deer.asset, height: scene * unit, width: scene * Living.deer.ratio * unit),
                      ),
                    ),
                    Positioned(
                      left: characterLeft * unit,
                      bottom: 0,
                      child: Character(Pose.dos, height: character * unit),
                    ),
                    Container(
                      constraints: BoxConstraints(minHeight: 60 * unit),
                      padding: EdgeInsets.fromLTRB(_left * unit, 4 * unit, 0, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppLogo(width: 23 * unit, height: null),
                          SizedBox(height: 1.6 * unit),
                          Text(
                            'Bon cadeau',
                            style: _ink(title, weight: FontWeight.w700).copyWith(fontFamily: Valeurs.policeTitre, height: 1, color: Valeurs.couleurVert),
                          ),
                          SizedBox(height: 1.6 * unit),
                          if (line.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.only(right: _right * unit),
                              child: Text(line, style: _ink(to)),
                            ),
                          if (words.isNotEmpty)
                            Padding(
                              // Beside the scene, 42 wide: a padding, that the height of the voucher counts, unlike a constraint
                              padding: EdgeInsets.only(top: unit, right: (long ? _right : 100 - _stub - _left - 42) * unit),
                              child: Text('« $words »', style: _ink(text)),
                            ),
                          SizedBox(height: 1.6 * unit),
                          const Spacer(),
                          if (long) SizedBox(height: 2 * unit),
                          Text('À saisir en ligne', style: _ink(2.3)),
                          SizedBox(height: 0.6 * unit),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 1.8 * unit, vertical: 1.1 * unit),
                            decoration: BoxDecoration(
                              color: Valeurs.couleurJaune,
                              borderRadius: BorderRadius.circular(1.4 * unit),
                              border: Border.all(color: Valeurs.couleurEncre, width: (0.27 * unit).clamp(1.5, 2)),
                            ),
                            child: Text('XXXX-XXXX-XXXX-XXXX', style: _ink(2.7, weight: FontWeight.w900)),
                          ),
                          SizedBox(height: 5 * unit),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            CustomPaint(
              foregroundPainter: _Perforation(width: (0.4 * unit).clamp(2, 3)),
              child: Container(
                width: _stub * unit,
                color: Valeurs.couleurVanille,
                padding: EdgeInsets.all(3 * unit),
                child: Opacity(
                  opacity: preview.faded ? 0.35 : 1,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PriceOval(amount: preview.amount.toDouble(), scale: 5 * unit / Valeurs.texte26),
                      SizedBox(height: 4 * unit),
                      Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Bon de '),
                            TextSpan(
                              text: '${preview.amount}\u00a0€',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: ', valable jusqu\'au '),
                            TextSpan(
                              text: voucherValidity(),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            const TextSpan(text: ' sur toutes les balades avec paiement en ligne'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: _ink(2.2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The dashes between the voucher and its stub.
class _Perforation extends CustomPainter {
  const _Perforation({required this.width});

  final double width;

  @override
  void paint(Canvas canvas, Size size) => drawDashes(
    canvas,
    Path()
      ..moveTo(width / 2, 0)
      ..lineTo(width / 2, size.height),
    Paint()
      ..color = Valeurs.couleurAvertissement
      ..style = PaintingStyle.stroke
      ..strokeWidth = width,
    dash: width * 2.5,
    gap: width * 1.5,
  );

  @override
  bool shouldRepaint(_Perforation oldDelegate) => oldDelegate.width != width;
}
