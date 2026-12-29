import 'package:balade/themes/lucide_icons.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// A white block on the background of the page, its [children] separated by thin lines.
class ManagementPanel extends StatelessWidget {
  const ManagementPanel({super.key, required this.children, this.divided = true});

  final List<Widget> children;

  /// Draws a line between the children.
  final bool divided;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Valeurs.couleurSurface,
      borderRadius: BorderRadius.circular(Valeurs.coinBloc),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[if (divided && i > 0) const Divider(height: 1), children[i]],
        ],
      ),
    );
  }
}

/// A row of a panel or of a list, tappable as a whole.
class ManagementRow extends StatelessWidget {
  const ManagementRow({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: Valeurs.espace12, vertical: Valeurs.espace8),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: Valeurs.pageCible),
      child: Padding(
        padding: padding,
        child: Align(alignment: Alignment.centerLeft, heightFactor: 1, child: child),
      ),
    );
    if (onTap == null) return content;
    // The ring stays inside: the panel clips what goes past its edges
    return FocusRing(
      gap: -FocusRing.width,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}

/// Two things at both ends of a line, as a name and its status; the second goes under the first when they do not fit.
class ManagementEnds extends StatelessWidget {
  const ManagementEnds({super.key, required this.start, required this.end});

  final Widget start;
  final Widget end;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Valeurs.espace8,
      children: [start, end],
    ),
  );
}

/// The way to another page, told in two lines.
class ManagementLinkTile extends StatelessWidget {
  const ManagementLinkTile({super.key, required this.icon, required this.title, required this.detail, required this.onTap});

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ManagementRow(
      padding: const EdgeInsets.all(Valeurs.espace16),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: Valeurs.espace12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                Text(detail, style: text.labelSmall),
              ],
            ),
          ),
          const SizedBox(width: Valeurs.espace8),
          const Icon(LucideIcons.chevronRight, color: Valeurs.couleurTexteSecond),
        ],
      ),
    );
  }
}
