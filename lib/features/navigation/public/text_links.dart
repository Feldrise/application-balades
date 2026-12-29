import 'package:balade/core/widgets/whole_words.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// An underlined green link alone on its line, or among others, in a 48 px target: « Tout le programme »,
/// « Modifier ». Nothing glued to it. Read as a link, or as a button when it [acts] on the page.
class UnderlinedLink extends StatelessWidget {
  const UnderlinedLink({
    super.key,
    required this.label,
    required this.onTap,
    this.color = Valeurs.couleurVert,
    this.acts = false,
    this.semanticLabel,
    this.isDate = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final bool acts;
  final String? semanticLabel;

  /// A date, a place or a price reads in ink, at 7:1, even in a link: only its line keeps the [color].
  final bool isDate;

  @override
  Widget build(BuildContext context) {
    return _TextTarget(
      onTap: onTap,
      link: !acts,
      child: WholeWords(
        child: Text(
          label,
          semanticsLabel: semanticLabel,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: isDate ? Valeurs.couleurEncre : color,
            decoration: TextDecoration.underline,
            decorationColor: color,
            decorationThickness: isDate ? 2 : 1.5,
          ),
        ),
      ),
    );
  }
}

/// « Toutes les balades » after an arrow: back to the page before.
class BackLink extends StatelessWidget {
  const BackLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _TextTarget(
    onTap: onTap,
    link: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(LucideIcons.arrowLeft),
        const SizedBox(width: Valeurs.espace8),
        Flexible(
          child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Valeurs.couleurVert)),
        ),
      ],
    ),
  );
}

class _TextTarget extends StatelessWidget {
  const _TextTarget({required this.onTap, required this.link, required this.child});

  final VoidCallback? onTap;
  final bool link;
  final Widget child;

  @override
  // Never stretched: only the words can be touched, whatever the column around
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    widthFactor: 1,
    heightFactor: 1,
    child: Semantics(
      link: link,
      button: !link,
      child: FocusRing(
        gap: 0,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Valeurs.coinVignette),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: Valeurs.pageCible),
            child: Align(alignment: Alignment.centerLeft, widthFactor: 1, heightFactor: 1, child: child),
          ),
        ),
      ),
    ),
  );
}
