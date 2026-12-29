import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// How a status reads; the word alone is enough, the colour only helps.
enum StatusTone {
  plain(Valeurs.couleurEncre),
  good(Valeurs.couleurVert),
  soon(Valeurs.couleurAvertissement),
  over(Valeurs.couleurErreur),

  /// Waits for the person: the only one with a background, yellow outlined in ink.
  yours(Valeurs.couleurEncre);

  const StatusTone(this.color);

  final Color color;
}

/// Where a booking, a balade or a voucher stands, in one or two bold words.
class StatusText extends StatelessWidget {
  const StatusText(this.label, {super.key, this.tone = StatusTone.plain, this.textAlign, this.dense = false});

  final String label;
  final StatusTone tone;
  final TextAlign? textAlign;

  /// At the size of the tables of the Espace guide.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final words = CleanBreaks(
      child: Text(
        label,
        textAlign: textAlign,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: tone.color, fontSize: dense ? Valeurs.texte14 : null, height: dense ? 1.4 : null),
      ),
    );
    if (tone != StatusTone.yours) return words;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace8),
      decoration: BoxDecoration(
        color: Valeurs.couleurJaune,
        borderRadius: BorderRadius.circular(Valeurs.coinVignette),
        border: Border.all(color: Valeurs.couleurEncre, width: 2),
      ),
      child: words,
    );
  }
}
