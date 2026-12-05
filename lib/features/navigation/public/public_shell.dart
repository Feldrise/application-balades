import 'package:balade/features/navigation/public/public_top_bar.dart';
import 'package:balade/themes/charte.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// The shell of every public page: the [PublicTopBar] over the page. The page brings its own scroll and footer,
/// through [PublicPage]. [path] is the location shown, to mark its entry in the bar and the menu.
class PublicShell extends StatelessWidget {
  const PublicShell({super.key, required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Charte.background,
      child: Column(
        // Laid out bottom-up so the bar is painted after the page: the modal barrier of the page's route blocks the
        // semantics of whatever is painted before it, and screen readers would miss the bar
        verticalDirection: VerticalDirection.up,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            // Horizontal strips (dates, chips, cards) also drag with a mouse or a trackpad, e.g. a narrow browser window
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              child: MediaQuery.removePadding(context: context, removeTop: true, child: child),
            ),
          ),
          SafeArea(bottom: false, child: PublicTopBar(path: path)),
        ],
      ),
    );
  }
}
