import 'dart:math' as math;

import 'package:balade/features/ramble/public/ramble_facts.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// « dès 12 € » in the oval of the logo, flat green, the amount in yellow, slightly tilted: a reminder that catches the
/// eye, once per page, in a ticket or beside a voucher. The amount is always written in ink too, next to it. [caption]
/// is the small word above, « dès » when the balade has several tariffs. Read out in one go.
class PriceOval extends StatelessWidget {
  const PriceOval({super.key, required this.amount, this.caption, this.scale = 1});

  final double amount;
  final String? caption;

  /// Its size in the drawing of a voucher, where everything follows the width; 1 on a page.
  final double scale;

  @override
  Widget build(BuildContext context) {
    final label = euros(amount);
    const style = TextStyle(fontFamily: Valeurs.policeTexte, height: 1.1);
    return Semantics(
      label: [?caption, label].join(' '),
      excludeSemantics: true,
      child: Transform.rotate(
        angle: -6 * math.pi / 180,
        child: Container(
          constraints: BoxConstraints(minWidth: 104 * scale, minHeight: 68 * scale),
          padding: EdgeInsets.symmetric(horizontal: Valeurs.espace16 * scale, vertical: Valeurs.espace8 * scale),
          decoration: const ShapeDecoration(color: Valeurs.couleurOvale, shape: OvalBorder()),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (caption != null)
                Text(
                  caption!,
                  style: style.copyWith(fontSize: Valeurs.texte14 * scale, fontWeight: FontWeight.w900, color: Valeurs.couleurSurface),
                ),
              Text(
                label,
                softWrap: false,
                style: style.copyWith(fontSize: Valeurs.texte26 * scale, fontWeight: FontWeight.w900, color: Valeurs.couleurJaune),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
