import 'package:balade/features/navigation/public/public.dart';
import 'package:flutter/material.dart';

/// The frame of the booker's pages in the public site: a [PublicPageHeader] then [child] on the grid, at a readable
/// width, ending with the footer.
class BookerPageFrame extends StatelessWidget {
  const BookerPageFrame({super.key, required this.title, this.subtitle, this.leading, this.actions = const [], required this.child});

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PublicPage(
      children: [
        PublicPageHeader(title: title, subtitle: subtitle, leading: leading, actions: actions),
        PublicGrid(
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: child),
          ),
        ),
      ],
    );
  }
}
