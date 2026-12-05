import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The plain title of a public page, on the grid: an optional [overline], the title in Lato 800, an optional
/// [subtitle]. [leading] (e.g. a back button) sits before the title, [actions] (icon buttons) after it, [bottom]
/// (e.g. a search field) under it.
class PublicPageHeader extends StatelessWidget {
  const PublicPageHeader({super.key, required this.title, this.overline, this.subtitle, this.leading, this.actions = const [], this.bottom});

  final String title;
  final String? overline;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.only(top: wide ? 48 : 24, bottom: wide ? 28 : 16),
      child: PublicGrid(
        child: IconTheme(
          data: const IconThemeData(color: Charte.shadowGreen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 4)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (overline != null) ...[Overline(overline!), const SizedBox(height: 8)],
                        Semantics(
                          header: true,
                          headingLevel: 1,
                          child: Text(title, style: text.headlineLarge?.copyWith(fontSize: wide ? 34 : 26)),
                        ),
                        if (subtitle != null) ...[const SizedBox(height: 6), Text(subtitle!, style: text.bodyLarge?.copyWith(color: Charte.muted))],
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ),
              if (bottom != null) ...[const SizedBox(height: 16), bottom!],
            ],
          ),
        ),
      ),
    );
  }
}
