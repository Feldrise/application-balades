import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// A choice among others: a place, a guide, an amount. Chosen, it turns green and takes a check, so that it reads
/// without its colour; touched again, it is up to the caller to take it back. [detail] goes under the [label].
class ChoiceButton extends StatelessWidget {
  const ChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
    this.trailing,
    this.detail,
    this.background = Valeurs.couleurFond,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  /// After the label, e.g. the ▾ of a choice that opens a menu.
  final IconData? trailing;
  final String? detail;

  /// Its colour until it is chosen: white on the background of the page, the background of the page in a white block.
  final Color background;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = selected ? Valeurs.couleurSurface : Valeurs.couleurEncre;
    final corners = BorderRadius.circular(Valeurs.coinBouton);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: [label, ?detail].join(', '),
      child: FocusRing(
        borderRadius: corners,
        child: Material(
          color: selected ? Valeurs.couleurVert : background,
          borderRadius: corners,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Valeurs.pageCible, minWidth: Valeurs.pageCible),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Valeurs.espace16, vertical: Valeurs.espace4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (selected) ...[const Icon(LucideIcons.check, color: Valeurs.couleurSurface), const SizedBox(width: Valeurs.espace8)],
                      if (leading != null) ...[leading!, const SizedBox(width: Valeurs.espace8)],
                      Flexible(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label, style: text.labelMedium?.copyWith(color: color, height: 1.2)),
                            if (detail != null)
                              Text(detail!, style: text.labelSmall?.copyWith(color: selected ? color : Valeurs.couleurTexteSecond, height: 1.2)),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[const SizedBox(width: Valeurs.espace4), Icon(trailing, color: color)],
                    ],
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
