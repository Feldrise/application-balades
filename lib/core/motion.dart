import 'package:balade/themes/valeurs.dart';
import 'package:flutter/widgets.dart';

/// How long the answer to a gesture lasts: nothing moves when the device asks for fewer animations.
Duration gestureDuration(BuildContext context) => MediaQuery.disableAnimationsOf(context) ? Duration.zero : Valeurs.mouvementGeste;

/// Scrolls the page to the widget under [key], once it is laid out.
void bringIntoView(GlobalKey key, {double alignment = 0}) => WidgetsBinding.instance.addPostFrameCallback((_) {
  final target = key.currentContext;
  if (target != null && target.mounted) {
    Scrollable.ensureVisible(target, alignment: alignment, duration: gestureDuration(target), curve: Curves.easeOut);
  }
});
