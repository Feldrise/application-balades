import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The yellow call-to-action button of the gift voucher: ink text, a 2 px ink outline and a shadow green shadow
/// offset by 4 px. Only to book, to offer and to pay; every other main button is the shadow green [FilledButton].
class CallToActionButton extends StatelessWidget {
  const CallToActionButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = false}) : compact = false;

  /// The compact variant of the top bar: 44 px high, its shadow offset by 3 px so it stays inside the bar.
  const CallToActionButton.compact({super.key, required this.label, required this.onPressed, this.icon}) : compact = true, expand = false;

  final String label;

  /// Disabled when null.
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Takes the whole width available, e.g. at the bottom of a form on a phone.
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final radius = BorderRadius.circular(compact ? 10 : 12);
    final offset = compact ? 3.0 : 4.0;
    final style = Theme.of(
      context,
    ).textTheme.labelLarge?.copyWith(fontSize: compact ? 15 : 16, fontWeight: FontWeight.w900, color: Charte.ink, letterSpacing: 0.2);

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: compact ? 18 : 20, color: Charte.ink), const SizedBox(width: 8)],
        Flexible(
          child: Text(label, style: style, textAlign: TextAlign.center),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Padding(
        // Room for the offset shadow, so it is never clipped by the parent
        padding: EdgeInsets.only(right: offset, bottom: offset),
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: FocusRing(
            borderRadius: radius,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                boxShadow: enabled ? [BoxShadow(color: Charte.shadowGreen, offset: Offset(offset, offset))] : null,
              ),
              child: Material(
                color: Charte.yellow,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: const BorderSide(color: Charte.ink, width: 2),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onPressed,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: compact ? 44 : 52),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: compact ? 16 : 22, vertical: 8),
                      child: Center(widthFactor: expand ? null : 1, heightFactor: 1, child: content),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
