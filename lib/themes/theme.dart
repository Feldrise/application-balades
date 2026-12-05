import 'package:balade/themes/charte.dart';
import 'package:flutter/material.dart';

/// The text theme of titles and interface: [base] in Lato, the embedded font.
TextTheme latoTextTheme(TextTheme base) => base.apply(fontFamily: Charte.lato);

/// The text theme of titles: [base] in Zilla Slab, the embedded slab serif that answers the « BALADE » of the logo.
TextTheme zillaSlabTextTheme(TextTheme base) => base.apply(fontFamily: Charte.zillaSlab);

/// The text theme of running text: [base] in Lora, the embedded font.
TextTheme loraTextTheme(TextTheme base) => base.apply(fontFamily: Charte.lora);

/// The A2 type scale: titles in Zilla Slab 700 (600 for the small ones), never in capitals, running text in Lora,
/// labels and buttons in Lato 700, in sentence case and untracked.
TextTheme a2TextTheme() {
  final base = Typography.material2021(platform: TargetPlatform.android).black;
  final slab = zillaSlabTextTheme(base);
  final lato = latoTextTheme(base);
  final lora = loraTextTheme(base);
  TextStyle title(TextStyle? style, double size, FontWeight weight, {double height = 1.15}) =>
      style!.copyWith(fontSize: size, fontWeight: weight, height: height, letterSpacing: 0, color: Charte.ink);
  TextStyle body(TextStyle? style, double size, {Color color = Charte.ink}) => style!.copyWith(fontSize: size, height: 1.5, letterSpacing: 0, color: color);

  return TextTheme(
    displayLarge: title(slab.displayLarge, 48, FontWeight.w700, height: 1.05).copyWith(letterSpacing: -0.5),
    displayMedium: title(slab.displayMedium, 40, FontWeight.w700, height: 1.08),
    displaySmall: title(slab.displaySmall, 34, FontWeight.w700, height: 1.1),
    headlineLarge: title(slab.headlineLarge, 34, FontWeight.w700, height: 1.12),
    headlineMedium: title(slab.headlineMedium, 28, FontWeight.w700),
    headlineSmall: title(slab.headlineSmall, 22, FontWeight.w700),
    titleLarge: title(slab.titleLarge, 20, FontWeight.w600, height: 1.2),
    titleMedium: title(lato.titleMedium, 16, FontWeight.w700, height: 1.3),
    titleSmall: title(lato.titleSmall, 14, FontWeight.w700, height: 1.3),
    bodyLarge: body(lora.bodyLarge, 16),
    bodyMedium: body(lora.bodyMedium, 15),
    bodySmall: body(lora.bodySmall, 14, color: Charte.muted),
    labelLarge: title(lato.labelLarge, 16, FontWeight.w700, height: 1.2),
    labelMedium: title(lato.labelMedium, 14, FontWeight.w700, height: 1.2),
    labelSmall: title(lato.labelSmall, 13, FontWeight.w700, height: 1.25).copyWith(color: Charte.muted),
  );
}

/// The colour roles of A2: ink on a light background, shadow green for action, dark red on pale pink for errors.
ColorScheme a2ColorScheme() => const ColorScheme(
  brightness: Brightness.light,
  primary: Charte.shadowGreen,
  onPrimary: Colors.white,
  primaryContainer: Charte.paleGreen,
  onPrimaryContainer: Charte.shadowGreen,
  secondary: Charte.iconGreen,
  onSecondary: Colors.white,
  secondaryContainer: Charte.paleGreen,
  onSecondaryContainer: Charte.ink,
  tertiary: Charte.ink,
  onTertiary: Colors.white,
  tertiaryContainer: Charte.cream,
  onTertiaryContainer: Charte.ink,
  error: Charte.darkRed,
  onError: Colors.white,
  errorContainer: Charte.palePink,
  onErrorContainer: Charte.darkRed,
  surface: Charte.surface,
  onSurface: Charte.ink,
  onSurfaceVariant: Charte.muted,
  outline: Charte.muted,
  outlineVariant: Charte.line,
  shadow: Colors.black,
  scrim: Colors.black,
  inverseSurface: Charte.ink,
  onInverseSurface: Colors.white,
  inversePrimary: Charte.accentBottom,
  surfaceTint: Colors.transparent,
  surfaceDim: Color(0xffe4ebe3),
  surfaceBright: Charte.surface,
  surfaceContainerLowest: Charte.surface,
  surfaceContainerLow: Charte.background,
  surfaceContainer: Color(0xffeff3ed),
  surfaceContainerHigh: Color(0xffe9efe7),
  surfaceContainerHighest: Color(0xffe2e9e1),
);

/// The theme of the app, charter A2 « Forêt + Ticket ». The Espace guide derives its sober variant from it.
ThemeData a2Theme() {
  final scheme = a2ColorScheme();
  final text = a2TextTheme();
  final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));
  const buttonSize = Size(64, 52);
  const buttonPadding = EdgeInsets.symmetric(horizontal: 22, vertical: 14);
  final buttonText = text.labelLarge;
  OutlineInputBorder field(Color color, {double width = 1}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color, width: width),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    fontFamily: Charte.lora,
    textTheme: text,
    scaffoldBackgroundColor: Charte.background,
    // The tint of a focused Material control; the custom controls draw a FocusRing instead
    focusColor: Charte.shadowGreen.withValues(alpha: 0.16),
    canvasColor: Charte.surface,
    dividerColor: Charte.line,
    dividerTheme: const DividerThemeData(color: Charte.line, thickness: 1, space: 1),
    iconTheme: const IconThemeData(color: Charte.iconGreen),
    appBarTheme: AppBarTheme(
      backgroundColor: Charte.surface,
      foregroundColor: Charte.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      color: Charte.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Charte.line),
      ),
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
        side: const BorderSide(color: Charte.shadowGreen, width: 1.5),
        minimumSize: buttonSize,
        padding: buttonPadding,
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Charte.shadowGreen, textStyle: buttonText, shape: buttonShape),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Charte.surface,
      // Hovered, a field stays white: grey, it would read as disabled
      hoverColor: Charte.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      labelStyle: text.bodyLarge?.copyWith(color: Charte.muted),
      floatingLabelStyle: text.bodyLarge?.copyWith(color: Charte.shadowGreen),
      // The edge of a field reads at 3:1 at least (scheme.outline, the muted grey); the hairlines stay Charte.line
      border: field(scheme.outline),
      enabledBorder: field(scheme.outline),
      focusedBorder: field(Charte.shadowGreen, width: 2),
      errorBorder: field(Charte.darkRed, width: 2),
      focusedErrorBorder: field(Charte.darkRed, width: 2),
      errorStyle: text.bodySmall?.copyWith(color: Charte.darkRed),
      // A help or an error wraps rather than being cut at a phone's width
      helperMaxLines: 3,
      errorMaxLines: 3,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Charte.surface,
      selectedColor: Charte.paleGreen,
      side: const BorderSide(color: Charte.line),
      labelStyle: text.labelMedium,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
      showCheckmark: false,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Charte.shadowGreen),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Charte.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Charte.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Charte.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: text.headlineSmall,
    ),
  );
}
