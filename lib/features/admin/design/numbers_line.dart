import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// Figures in a line of text, « 6/12 places prises, 2 confirmées », that wraps on a narrow screen. No box around them:
/// the list they count comes first.
class NumbersLine extends StatelessWidget {
  const NumbersLine({super.key, required this.numbers});

  /// Each figure and what it counts.
  final List<(String, String)> numbers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Wrap(
      spacing: Valeurs.espace24,
      children: [
        for (final (value, label) in numbers)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: const TextStyle(fontSize: Valeurs.texte20, fontWeight: FontWeight.w900),
                ),
                TextSpan(text: ' $label'),
              ],
            ),
            style: text.bodyMedium,
          ),
      ],
    );
  }
}
