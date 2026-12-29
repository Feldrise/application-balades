import 'package:balade/core/widgets/focus_loop.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/public_top_bar.dart';
import 'package:balade/themes/theme.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The shell of every public page: the [PublicTopBar] over the page, the [PublicMenu] of a phone under the bar, and
/// « Aller au contenu », the first stop of the keyboard. The page brings its own scroll and footer, through
/// [PublicPage]. [path] is the location shown, to mark its entry in the bar and the menu.
class PublicShell extends StatefulWidget {
  const PublicShell({super.key, required this.path, required this.child});

  final String path;
  final Widget child;

  @override
  State<PublicShell> createState() => _PublicShellState();
}

class _PublicShellState extends State<PublicShell> {
  final _content = FocusNode(debugLabel: 'content of the page', canRequestFocus: false, skipTraversal: true);
  final _menuButton = FocusNode(debugLabel: 'menu');

  /// Above everything: where the keyboard starts on each page, so that « Aller au contenu » is its first stop.
  final _start = FocusNode(debugLabel: 'start of the page', skipTraversal: true);
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    _startAtTheTop();
  }

  @override
  void didUpdateWidget(PublicShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path == widget.path) return;
    _menuOpen = false;
    _startAtTheTop();
  }

  /// A route takes the focus as it opens, which would lead the keyboard straight into the page, past the top bar.
  void _startAtTheTop() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) _start.requestFocus();
  });

  @override
  void dispose() {
    _content.dispose();
    _menuButton.dispose();
    _start.dispose();
    super.dispose();
  }

  void _closeMenu() => setState(() => _menuOpen = false);

  void _escapeMenu() {
    _closeMenu();
    _menuButton.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final wide = PublicLayout.isWide(context);
    final menuOpen = _menuOpen && !wide;
    return Theme(
      data: publicTheme(Theme.of(context), wide: wide),
      child: CallbackShortcuts(
        bindings: {if (menuOpen) const SingleActivator(LogicalKeyboardKey.escape): _escapeMenu},
        child: Material(
          color: Valeurs.couleurFond,
          child: FocusLoop(
            child: Stack(
              children: [
                Column(
                  // Laid out bottom-up so the bar is painted after the page: the modal barrier of the page's route blocks the
                  // semantics of whatever is painted before it, and screen readers would miss the bar
                  verticalDirection: VerticalDirection.up,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: FocusPart(
                        order: 3,
                        // Horizontal strips (dates, chips, cards) also drag with a mouse or a trackpad, e.g. a narrow browser window
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                          child: MediaQuery.removePadding(
                            context: context,
                            removeTop: true,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ExcludeFocus(
                                  excluding: menuOpen,
                                  child: ExcludeSemantics(
                                    excluding: menuOpen,
                                    child: Focus(focusNode: _content, child: widget.child),
                                  ),
                                ),
                                if (menuOpen) ...[
                                  GestureDetector(behavior: HitTestBehavior.opaque, excludeFromSemantics: true, onTap: _closeMenu),
                                  Align(
                                    alignment: Alignment.topCenter,
                                    child: SizedBox(
                                      width: double.infinity,
                                      // Takes the focus once open, for Escape to close it and the next stop to be its first entry
                                      child: Focus(
                                        autofocus: true,
                                        skipTraversal: true,
                                        child: PublicMenu(path: widget.path, onClose: _closeMenu),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SafeArea(
                      bottom: false,
                      child: FocusPart(
                        order: 2,
                        asWritten: true,
                        child: PublicTopBar(
                          path: widget.path,
                          menuOpen: menuOpen,
                          menuFocus: _menuButton,
                          onMenu: () => setState(() => _menuOpen = !_menuOpen),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: -200,
                  left: 0,
                  child: FocusPart(
                    order: 0,
                    child: Focus(focusNode: _start, includeSemantics: false, child: const SizedBox(width: 1, height: 1)),
                  ),
                ),
                _SkipLink(onActivated: () => _content.traversalDescendants.firstOrNull?.requestFocus()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// « Aller au contenu », above the screen until the keyboard reaches it: past the top bar, to the first control of the
/// page.
class _SkipLink extends StatefulWidget {
  const _SkipLink({required this.onActivated});

  final VoidCallback onActivated;

  @override
  State<_SkipLink> createState() => _SkipLinkState();
}

class _SkipLinkState extends State<_SkipLink> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => Positioned(
    top: _focused ? Valeurs.espace8 : -100,
    left: Valeurs.espace8,
    child: FocusPart(
      order: 1,
      child: OutlinedButton(
        onFocusChange: (focused) => setState(() => _focused = focused),
        onPressed: widget.onActivated,
        child: const Text('Aller au contenu'),
      ),
    ),
  );
}
