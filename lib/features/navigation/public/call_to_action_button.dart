import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/motion.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/dashed_shape.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The yellow button outlined in ink, over its green shadow: what the page waits for the person to do. One per screen;
/// the other actions take an [OutlinedButton], white outlined in green. Pressed, it goes down on its shadow.
class CallToActionButton extends StatefulWidget {
  const CallToActionButton({super.key, required this.label, required this.onPressed, this.expand = false});

  final String label;

  /// Impossible for now when null: outlined in dashes, without shadow.
  final VoidCallback? onPressed;

  /// Takes the whole width available, e.g. in a ticket.
  final bool expand;

  @override
  State<CallToActionButton> createState() => _CallToActionButtonState();
}

class _CallToActionButtonState extends State<CallToActionButton> {
  static const _corners = BorderRadius.all(Radius.circular(Valeurs.coinBouton));
  static const _drop = 4.0;

  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final down = _pressed && enabled;
    final style = Theme.of(context).textTheme.labelLarge?.copyWith(
      fontSize: Valeurs.texte17,
      fontWeight: FontWeight.w900,
      height: 1.2,
      color: enabled ? Valeurs.couleurEncre : Valeurs.couleurTexteSecond,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedContainer(
        duration: gestureDuration(context),
        curve: Curves.easeOut,
        // The room of the shadow, where the button goes down
        margin: down ? const EdgeInsets.only(left: _drop, top: _drop) : const EdgeInsets.only(right: _drop, bottom: _drop),
        decoration: BoxDecoration(
          borderRadius: _corners,
          boxShadow: [if (enabled) BoxShadow(color: Valeurs.couleurVert, offset: down ? Offset.zero : const Offset(_drop, _drop))],
        ),
        child: FocusRing(
          borderRadius: _corners,
          child: Material(
            color: enabled ? Valeurs.couleurJaune : Valeurs.couleurFond,
            shape: enabled
                ? const RoundedRectangleBorder(
                    borderRadius: _corners,
                    side: BorderSide(color: Valeurs.couleurEncre, width: 2),
                  )
                : const DashedRectangleBorder(
                    borderRadius: _corners,
                    side: BorderSide(color: Valeurs.couleurTexteSecond, width: 2),
                  ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace24, vertical: Valeurs.espace8),
                  child: Center(
                    widthFactor: widget.expand ? null : 1,
                    heightFactor: 1,
                    child: CleanBreaks(
                      child: Text(widget.label, style: style, textAlign: TextAlign.center),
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
