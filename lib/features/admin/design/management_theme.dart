import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The colours proper to the Espace guide: its reservation statuses, distinct at a glance in a list. Everything else
/// comes from [Valeurs].
abstract final class ManagementColors {
  static const confirmed = Valeurs.couleurVert;
  static const pending = Valeurs.couleurAvertissement;
  static const waitingList = Valeurs.couleurEncre;
  static const cancelled = Valeurs.couleurErreur;
  static const draft = Valeurs.couleurTexteSecond;
}

/// Screen sizes of the management area: bottom bar on a phone, icon rail on a tablet, full sidebar on desktop.
abstract final class ManagementBreakpoints {
  static const double tablet = 600;
  static const double desktop = 1024;

  static bool isPhone(BuildContext context) => MediaQuery.sizeOf(context).width < tablet;

  static bool isDesktop(BuildContext context) => MediaQuery.sizeOf(context).width >= desktop;

  /// Horizontal padding of the page content.
  static double gutter(BuildContext context) => isDesktop(context) ? 28 : 16;
}

/// The sober variant of the theme for the Espace guide, built from the app theme [base]: Lato everywhere (titles in Lato 800,
/// never in capitals), the current density (10 px corners, tight type scale), white panels on the light background.
/// No yellow button, no price oval, no « À OFFRIR » here.
ThemeData managementTheme(ThemeData base) {
  final text = base.textTheme;
  final body = (text.bodyMedium ?? const TextStyle()).copyWith(fontFamily: Valeurs.policeTexte, letterSpacing: 0);

  TextStyle lato(double size, FontWeight weight) => body.copyWith(fontSize: size, fontWeight: weight, height: 1.3, color: Valeurs.couleurEncre);
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 12);
  const buttonSize = Size(48, 44);
  final buttonText = lato(14, FontWeight.w700);
  OutlineInputBorder field(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: width),
  );

  final textTheme = text.copyWith(
    displayLarge: lato(34, FontWeight.w900),
    displayMedium: lato(30, FontWeight.w900),
    displaySmall: lato(28, FontWeight.w900),
    headlineLarge: lato(26, FontWeight.w900),
    headlineMedium: lato(24, FontWeight.w900),
    headlineSmall: lato(22, FontWeight.w900),
    titleLarge: lato(18, FontWeight.w900),
    titleMedium: lato(15, FontWeight.w900),
    titleSmall: lato(14, FontWeight.w700),
    bodyLarge: lato(15, FontWeight.w400),
    bodyMedium: lato(14, FontWeight.w400),
    bodySmall: lato(12.5, FontWeight.w400).copyWith(color: Valeurs.couleurTexteSecond),
    labelLarge: lato(14, FontWeight.w700),
    labelMedium: lato(12.5, FontWeight.w700),
    labelSmall: lato(11, FontWeight.w700).copyWith(letterSpacing: 0.4, color: Valeurs.couleurTexteSecond),
  );

  return base.copyWith(
    scaffoldBackgroundColor: Valeurs.couleurFond,
    textTheme: textTheme,
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      labelStyle: lato(15, FontWeight.w400).copyWith(color: Valeurs.couleurTexteSecond),
      floatingLabelStyle: lato(15, FontWeight.w400).copyWith(color: Valeurs.couleurVert),
      hintStyle: lato(15, FontWeight.w400).copyWith(color: Valeurs.couleurTexteSecond),
      helperStyle: lato(12.5, FontWeight.w400).copyWith(color: Valeurs.couleurTexteSecond),
      counterStyle: lato(12.5, FontWeight.w400).copyWith(color: Valeurs.couleurTexteSecond),
      errorStyle: lato(12.5, FontWeight.w400).copyWith(color: Valeurs.couleurErreur),
      border: field(Valeurs.couleurFilet),
      enabledBorder: field(Valeurs.couleurFilet),
      focusedBorder: field(Valeurs.couleurVert, width: 2),
      errorBorder: field(Valeurs.couleurErreur, width: 2),
      focusedErrorBorder: field(Valeurs.couleurErreur, width: 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Valeurs.couleurVert,
        foregroundColor: Colors.white,
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: Valeurs.couleurVert,
        foregroundColor: Colors.white,
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Valeurs.couleurVert,
        side: const BorderSide(color: Valeurs.couleurVert),
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Valeurs.couleurVert, textStyle: buttonText, shape: buttonShape),
    ),
    cardTheme: base.cardTheme.copyWith(
      color: Valeurs.couleurSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Valeurs.couleurFilet),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Valeurs.couleurSurface,
      selectedColor: Valeurs.couleurFond,
      side: const BorderSide(color: Valeurs.couleurFilet),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: lato(12.5, FontWeight.w400),
      secondaryLabelStyle: lato(12.5, FontWeight.w700).copyWith(color: Valeurs.couleurVert),
      showCheckmark: false,
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: Valeurs.couleurSurface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titleTextStyle: lato(20, FontWeight.w900),
      contentTextStyle: lato(14, FontWeight.w400),
    ),
    snackBarTheme: base.snackBarTheme.copyWith(contentTextStyle: lato(14, FontWeight.w400).copyWith(color: Colors.white)),
  );
}
