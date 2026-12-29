import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The bar at the bottom of a phone, when the button of the ticket is far: what it costs, and the action.
class PublicBottomBar extends StatelessWidget {
  const PublicBottomBar({super.key, required this.amount, required this.caption, required this.button});

  final String? amount;
  final String caption;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: const BoxDecoration(
        color: Valeurs.couleurSurface,
        border: Border(top: BorderSide(color: Valeurs.couleurFilet)),
      ),
      padding: const EdgeInsets.fromLTRB(Valeurs.espace16, Valeurs.espace12, Valeurs.espace16, Valeurs.espace12),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final words = Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (amount != null) Text(amount!, style: text.titleMedium?.copyWith(height: 1.3)),
                Text(caption, style: text.labelSmall?.copyWith(height: 1.3)),
              ],
            );
            // With a large text, the button takes its own line
            if (constraints.maxWidth / MediaQuery.textScalerOf(context).scale(1) < 280) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  words,
                  const SizedBox(height: Valeurs.espace8),
                  button,
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: words),
                const SizedBox(width: Valeurs.espace16),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
                  child: button,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
