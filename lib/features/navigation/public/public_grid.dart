import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The layout rules shared by every public page.
abstract final class PublicLayout {
  /// From this width on, the public pages take their desktop layout (top bar with links, side-by-side columns).
  static const double wideBreakpoint = 900;

  /// The single grid of the public pages: content at most this wide, margins included.
  static const double maxWidth = Valeurs.pageLargeur + 2 * Valeurs.espace24;

  /// The width the desktop layout needs once divided by the text scale: with a large text (200 % on a small laptop),
  /// the links of the top bar and the side-by-side columns would not fit, and the phone layout takes over.
  static const double wideScaledBreakpoint = 640;

  static bool isWide(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= wideBreakpoint && width / MediaQuery.textScalerOf(context).scale(1) >= wideScaledBreakpoint;
  }

  /// The side margin of the grid.
  static double margin(BuildContext context) => isWide(context) ? Valeurs.espace24 : Valeurs.espace16;

  /// The room between the top bar and the first words of a page.
  static double top(BuildContext context) => isWide(context) ? Valeurs.espace48 : Valeurs.espace24;
}

/// The single grid of the public pages: [child] centred, as wide as the design system allows, with the side margins of
/// [PublicLayout]. The top bar, the sections and the footer all start from its edge.
class PublicGrid extends StatelessWidget {
  const PublicGrid({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: PublicLayout.maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: PublicLayout.margin(context)),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

/// The content and its aside, 368 px wide, side by side on desktop; one under the other on a phone, the aside first
/// when [asideFirst]. The keyboard goes through one, then the other. [leading] puts the aside on the left, like the filters of the programme.
class PublicColumns extends StatelessWidget {
  const PublicColumns({super.key, required this.content, required this.aside, this.asideFirst = false, this.leading = false});

  static const double asideWidth = 368;

  final Widget content;
  final Widget aside;
  final bool asideFirst;
  final bool leading;

  @override
  Widget build(BuildContext context) {
    if (!PublicLayout.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          asideFirst ? aside : content,
          const SizedBox(height: Valeurs.espace24),
          asideFirst ? content : aside,
        ],
      );
    }
    final side = SizedBox(
      width: asideWidth,
      child: FocusTraversalGroup(child: aside),
    );
    final main = Expanded(child: FocusTraversalGroup(child: content));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        leading ? side : main,
        const SizedBox(width: Valeurs.espace48),
        leading ? main : side,
      ],
    );
  }
}

/// A white block on the background of the page, without outline or shadow: the space around it sets it apart.
class PublicBlock extends StatelessWidget {
  const PublicBlock({super.key, required this.child, this.padding = const EdgeInsets.all(Valeurs.espace24)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(color: Valeurs.couleurSurface, borderRadius: BorderRadius.circular(Valeurs.coinBloc)),
    // The ink of the rows and boxes ticked inside shows on the white
    child: Material(type: MaterialType.transparency, child: child),
  );
}

/// The title of a page and the sentence under it.
class PageHeading extends StatelessWidget {
  const PageHeading({super.key, required this.title, this.lead});

  final String title;
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          headingLevel: 1,
          child: CleanBreaks(child: Text(title, style: text.displayLarge)),
        ),
        if (lead != null) ...[
          const SizedBox(height: Valeurs.espace16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: CleanBreaks(
              child: Text(lead!, style: text.bodyLarge?.copyWith(fontSize: PublicLayout.isWide(context) ? Valeurs.texte20 : Valeurs.texte17)),
            ),
          ),
        ],
      ],
    );
  }
}

/// The title of a part of a public page, with its link or its count at the end of the line, or under it when the room is
/// missing. No overline above it: the title says what the part holds.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Semantics(
      header: true,
      headingLevel: 2,
      child: CleanBreaks(child: Text(title, style: Theme.of(context).textTheme.headlineMedium)),
    );
    if (trailing == null) return heading;
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Valeurs.espace24,
        children: [heading, trailing!],
      ),
    );
  }
}

/// The room kept while something loads: said in words, since nothing moves by itself here.
class PublicLoading extends StatelessWidget {
  const PublicLoading({super.key, this.height = 240});

  final double height;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: height),
    child: Semantics(liveRegion: true, child: Text('Chargement…', style: Theme.of(context).textTheme.bodySmall)),
  );
}
