import 'package:flutter/widgets.dart';

/// Where the keyboard goes in a shell made of several parts: from one [FocusPart] to the next, in their order, whatever
/// their place on the screen, then back to the first one.
///
/// The page of a router is a focus scope of its own. Without this loop around it, the end of the page leads back to its
/// own start or to whatever Flutter finds first on the screen, and the bar or the menu beside it is never reached.
class FocusLoop extends StatelessWidget {
  const FocusLoop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => FocusScope(
    includeSemantics: false,
    child: FocusTraversalGroup(policy: OrderedTraversalPolicy(), child: child),
  );
}

/// A part gone through as a whole, in its [order] among the others of the page or of its [FocusLoop]; the controls
/// inside follow the reading order, or the one of their widgets when [asWritten].
class FocusPart extends StatelessWidget {
  const FocusPart({super.key, required this.order, this.asWritten = false, required this.child});

  final double order;
  final bool asWritten;
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalOrder(
    order: NumericFocusOrder(order),
    child: FocusTraversalGroup(policy: asWritten ? WidgetOrderTraversalPolicy() : ReadingOrderTraversalPolicy(), child: child),
  );
}
