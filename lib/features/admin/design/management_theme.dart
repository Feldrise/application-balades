import 'package:balade/themes/theme.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// Screen sizes of the management area: the menu under a phone, its icons alone on a tablet, its words on desktop.
abstract final class ManagementBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;

  static bool isPhone(BuildContext context) => MediaQuery.sizeOf(context).width < tablet;

  static bool isDesktop(BuildContext context) => MediaQuery.sizeOf(context).width >= desktop;

  /// Whether a table with columns holds on the screen: on desktop, unless the text is so large that its columns would cut
  /// their words. The rows of a phone take its place.
  static bool hasTable(BuildContext context) => isDesktop(context) && MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) >= 900;

  /// Horizontal padding of the page content.
  static double gutter(BuildContext context) => isDesktop(context) ? Valeurs.espace32 : Valeurs.espace16;
}

/// Whether the text grew too large for two things side by side on this screen: they go one under the other.
bool narrowForText(BuildContext context) => MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1) < 300;

/// The widest a form or a page made to be read gets.
const double managementReadingWidth = 720;

/// The theme of the Espace guide: the one of the public pages, with a smaller page title. The tables set their own, denser
/// texts (`TableText`). [wide] takes the title of a large screen.
ThemeData managementTheme(ThemeData base, {required bool wide}) {
  final theme = publicTheme(base, wide: false);
  final text = theme.textTheme;
  final title = text.displaySmall?.copyWith(fontSize: wide ? Valeurs.texte35 : Valeurs.texte26);
  const corners = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(Valeurs.coinBouton)));
  bool chosen(Set<WidgetState> states) => states.contains(WidgetState.selected);

  return theme.copyWith(
    textTheme: text.copyWith(displayLarge: title, displayMedium: title, displaySmall: title),
    checkboxTheme: base.checkboxTheme.copyWith(
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // 44 px in the rows of a table
      visualDensity: const VisualDensity(horizontal: -1, vertical: -1),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith((states) => chosen(states) ? Valeurs.couleurVert : Valeurs.couleurSurface),
        foregroundColor: WidgetStateProperty.resolveWith((states) => chosen(states) ? Valeurs.couleurSurface : Valeurs.couleurEncre),
        iconColor: WidgetStateProperty.resolveWith((states) => chosen(states) ? Valeurs.couleurSurface : Valeurs.couleurEncre),
        side: const WidgetStatePropertyAll(BorderSide(color: Valeurs.couleurVert, width: 2)),
        shape: const WidgetStatePropertyAll(corners),
        minimumSize: const WidgetStatePropertyAll(Size(Valeurs.pageCible, 48)),
        // One above the other, the buttons keep a height one can touch
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Valeurs.espace12, vertical: Valeurs.espace12)),
        textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(height: 1.2)),
      ),
    ),
    listTileTheme: ListTileThemeData(titleTextStyle: text.titleMedium, subtitleTextStyle: text.labelSmall, iconColor: Valeurs.couleurVert),
    popupMenuTheme: PopupMenuThemeData(color: Valeurs.couleurSurface, surfaceTintColor: Colors.transparent, shape: corners, textStyle: text.bodyMedium),
  );
}
