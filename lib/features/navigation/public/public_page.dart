import 'package:balade/core/widgets/focus_loop.dart';
import 'package:balade/features/navigation/public/public_footer.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A page of the public site: its content scrolls under the top bar of the shell and ends with the [PublicFooter],
/// at the bottom of the screen when the content is short.
///
/// Each of [children] takes the whole width: wrap the content in a [PublicGrid]. [bottomBar] stays fixed at the bottom
/// of the screen, e.g. a booking bar; the keyboard reaches it after the content, before the footer.
class PublicPage extends StatelessWidget {
  const PublicPage({super.key, this.children = const [], this.controller, this.bottomBar, this.title});

  final List<Widget> children;
  final ScrollController? controller;
  final Widget? bottomBar;

  /// The name of the page in the browser tab, the history and for screen readers: « [title] · Balade EcoLogique »,
  /// or « Balade EcoLogique » alone when null (the home page).
  final String? title;

  /// The name of the site, alone in the tab of the home page.
  static const siteName = 'Balade EcoLogique';

  /// « Le programme des balades · Balade EcoLogique ».
  static String documentTitle(String? title) => title == null || title.isEmpty ? siteName : '$title · $siteName';

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      backgroundColor: Valeurs.couleurFond,
      bottomNavigationBar: bottomBar == null ? null : FocusPart(order: 2, child: bottomBar!),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          controller: controller,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            // At least the screen high, the space left going between the content and the footer
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FocusPart(
                  order: 1,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: Valeurs.espace64),
                  // Gone through column by column
                  child: FocusPart(order: 3, asWritten: true, child: PublicFooter()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return PageTitle(
      title: documentTitle(title),
      child: FocusTraversalGroup(policy: OrderedTraversalPolicy(), child: page),
    );
  }
}

/// Names the browser tab [title] while the route of this page is the current one, like [Title] but leaving the tab to
/// the page above when another route covers it. Depending on whether the route is current also rebuilds it when it
/// becomes current again, e.g. back from a balade to the programme, so its title comes back to the tab. The widget
/// stays the same in both cases, so the page below keeps its state.
class PageTitle extends StatelessWidget {
  const PageTitle({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (ModalRoute.isCurrentOf(context) ?? true) {
      SystemChrome.setApplicationSwitcherDescription(ApplicationSwitcherDescription(label: title, primaryColor: Valeurs.couleurVert.toARGB32()));
    }
    return child;
  }
}
