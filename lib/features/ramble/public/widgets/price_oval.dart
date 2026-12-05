import 'dart:math' as math;

import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// « dès 12 € » in the green oval of the logo, the amount in yellow, slightly tilted, as on the gift voucher.
/// [caption] is the small word above the amount, in ink: « DÈS » when the balade has several tariffs, « EX. » for an
/// example amount.
class PriceOval extends StatelessWidget {
  const PriceOval({super.key, required this.amount, this.caption, this.width = 92});

  final double amount;
  final String? caption;
  final double width;

  /// A green outline all around the yellow amount, so that it stands out on the whole gradient of the oval.
  static const _outline = [
    Shadow(color: Charte.shadowGreen, offset: Offset(1, 1)),
    Shadow(color: Charte.shadowGreen, offset: Offset(-1, 1)),
    Shadow(color: Charte.shadowGreen, offset: Offset(1, -1)),
    Shadow(color: Charte.shadowGreen, offset: Offset(-1, -1)),
    Shadow(color: Charte.shadowGreen, offset: Offset(1.5, 1.5)),
  ];

  @override
  Widget build(BuildContext context) {
    final label = euros(amount);
    return Semantics(
      label: [?caption?.toLowerCase(), label].join(' '),
      excludeSemantics: true,
      child: Transform.rotate(
        angle: 0.07,
        child: Container(
          width: width,
          height: width * 0.64,
          padding: EdgeInsets.symmetric(horizontal: width * 0.12, vertical: width * 0.08),
          decoration: const BoxDecoration(gradient: Charte.accentGradient, borderRadius: BorderRadius.all(Radius.elliptical(100, 64))),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The caption keeps a legible size: only the amount shrinks to fit the oval.
              if (caption != null)
                Text(
                  caption!,
                  maxLines: 1,
                  softWrap: false,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontFamily: Charte.lato,
                    fontSize: math.max(11, width * 0.12),
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                    color: Charte.ink,
                    height: 1.1,
                  ),
                ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: Charte.lato,
                      fontSize: width * 0.27,
                      fontWeight: FontWeight.w900,
                      color: Charte.yellow,
                      height: 1,
                      shadows: _outline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
