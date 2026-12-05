import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The layout rules shared by every public page.
abstract final class PublicLayout {
  /// From this width on, the public pages take their desktop layout (top bar with links, side-by-side columns).
  static const double wideBreakpoint = 900;

  /// The single grid of the public pages: content at most this wide, margins included.
  static const double maxWidth = 1240;

  /// The width the desktop layout needs once divided by the text scale: with a large text (200 % on a small laptop),
  /// the links of the top bar and the side-by-side columns would not fit, and the phone layout takes over.
  static const double wideScaledBreakpoint = 640;

  static bool isWide(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= wideBreakpoint && width / MediaQuery.textScalerOf(context).scale(1) >= wideScaledBreakpoint;
  }

  /// The side margin of the grid: 40 px on desktop, 20 px on a phone.
  static double margin(BuildContext context) => isWide(context) ? 40 : 20;

  /// The space between two sections of a page: 96 px on desktop, 56 px on a phone.
  static double sectionGap(BuildContext context) => isWide(context) ? 96 : 56;
}

/// The single grid of the public pages: [child] centred, 1240 px at most, with the side margins of [PublicLayout].
/// The top bar, the sections and the footer all start from its edge.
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

/// A short hairline in the accent green of the logo, the gradient of the price oval.
class AccentRule extends StatelessWidget {
  const AccentRule({super.key, this.width = 32, this.height = 4});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(gradient: Charte.accentGradient, borderRadius: BorderRadius.circular(height / 2)),
    );
  }
}

/// The label of a group of rows, e.g. « À venir » above the reservations to come: Lato 700, 16 px, in sentence case
/// and untracked, never in capitals.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.color = Charte.ink});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color)),
    );
  }
}

/// The title of a section of a public page in Zilla Slab (36 px on desktop, 27 on a phone), with an optional [trailing]
/// link aligned on desktop. No overline above it: the title says what the section holds.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final heading = Semantics(
      header: true,
      headingLevel: 2,
      child: Text(title, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: wide ? 36 : 27)),
    );
    if (trailing == null || !wide) return heading;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: heading),
        trailing!,
      ],
    );
  }
}
