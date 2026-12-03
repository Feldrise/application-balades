import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The colours proper to the Espace guide: its reservation statuses, distinct at a glance in a list. Everything else
/// comes from the [Charte].
abstract final class ManagementColors {
  static const confirmed = Charte.shadowGreen;
  static const pending = Color(0xff8a5a00);
  static const waitingList = Color(0xff34557a);
  static const cancelled = Charte.darkRed;
  static const draft = Color(0xff6b6b6b);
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

/// The sober variant of A2 for the Espace guide, built from the app theme [base]: Lato everywhere (titles in Lato 800,
/// never in capitals), the current density (10 px corners, tight type scale), white panels on the light background.
/// No yellow button, no price oval, no « À OFFRIR » here.
ThemeData managementTheme(ThemeData base) {
  final text = base.textTheme;
  final body = (text.bodyMedium ?? const TextStyle()).copyWith(fontFamily: Charte.lato, letterSpacing: 0);

  TextStyle lato(double size, FontWeight weight) => body.copyWith(fontSize: size, fontWeight: weight, height: 1.3, color: Charte.ink);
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
    displaySmall: lato(28, FontWeight.w800),
    headlineLarge: lato(26, FontWeight.w800),
    headlineMedium: lato(24, FontWeight.w800),
    headlineSmall: lato(22, FontWeight.w800),
    titleLarge: lato(18, FontWeight.w800),
    titleMedium: lato(15, FontWeight.w800),
    titleSmall: lato(14, FontWeight.w700),
    bodyLarge: lato(15, FontWeight.w400),
    bodyMedium: lato(14, FontWeight.w400),
    bodySmall: lato(12.5, FontWeight.w400).copyWith(color: Charte.muted),
    labelLarge: lato(14, FontWeight.w700),
    labelMedium: lato(12.5, FontWeight.w700),
    labelSmall: lato(11, FontWeight.w800).copyWith(letterSpacing: 0.4, color: Charte.muted),
  );

  return base.copyWith(
    scaffoldBackgroundColor: Charte.background,
    textTheme: textTheme,
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      labelStyle: lato(15, FontWeight.w400).copyWith(color: Charte.muted),
      floatingLabelStyle: lato(15, FontWeight.w400).copyWith(color: Charte.shadowGreen),
      errorStyle: lato(12.5, FontWeight.w400).copyWith(color: Charte.darkRed),
      border: field(Charte.line),
      enabledBorder: field(Charte.line),
      focusedBorder: field(Charte.shadowGreen, width: 2),
      errorBorder: field(Charte.darkRed, width: 2),
      focusedErrorBorder: field(Charte.darkRed, width: 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: Charte.shadowGreen,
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
        backgroundColor: Charte.shadowGreen,
        foregroundColor: Colors.white,
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Charte.shadowGreen,
        side: const BorderSide(color: Charte.shadowGreen),
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Charte.shadowGreen, textStyle: buttonText, shape: buttonShape),
    ),
    cardTheme: base.cardTheme.copyWith(
      color: Charte.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Charte.line),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Charte.surface,
      selectedColor: Charte.paleGreen,
      side: const BorderSide(color: Charte.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: lato(12.5, FontWeight.w400),
      secondaryLabelStyle: lato(12.5, FontWeight.w800).copyWith(color: Charte.shadowGreen),
      showCheckmark: false,
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      backgroundColor: Charte.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    ),
    dialogTheme: base.dialogTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      titleTextStyle: lato(20, FontWeight.w800),
    ),
    snackBarTheme: base.snackBarTheme.copyWith(contentTextStyle: lato(14, FontWeight.w400).copyWith(color: Colors.white)),
  );
}
