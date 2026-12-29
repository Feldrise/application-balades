import 'package:balade/core/widgets/clean_breaks.dart';
import 'package:balade/core/widgets/focus_ring.dart';
import 'package:balade/themes/dashed_shape.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The type scale of the app: titles in Zilla Slab bold, everything else in Lato, at the sizes of the design system
/// only. [wide] takes the sizes of a large screen: the title of the page and the running text grow.
///
/// `displayLarge` is the title of a page, `headlineMedium` the title of a part, `titleLarge` the title of a card or of
/// a row; `titleMedium` and `labelLarge` are running text in bold, `bodySmall` a help, `labelSmall` a mention.
TextTheme appTextTheme({bool wide = false}) {
  final base = Typography.material2021(platform: TargetPlatform.android).black;
  final running = wide ? Valeurs.texte17 : Valeurs.texte16;
  TextStyle title(TextStyle? style, double size, double height) => style!.copyWith(
    fontFamily: Valeurs.policeTitre,
    fontSize: size,
    fontWeight: FontWeight.w700,
    height: height,
    letterSpacing: 0,
    color: Valeurs.couleurEncre,
  );
  TextStyle text(TextStyle? style, double size, {FontWeight weight = FontWeight.w400, Color color = Valeurs.couleurEncre}) =>
      style!.copyWith(fontFamily: Valeurs.policeTexte, fontSize: size, fontWeight: weight, height: 1.5, letterSpacing: 0, color: color);

  final page = wide ? Valeurs.texte46 : Valeurs.texte35;
  return TextTheme(
    displayLarge: title(base.displayLarge, page, 1.1),
    displayMedium: title(base.displayMedium, page, 1.1),
    displaySmall: title(base.displaySmall, page, 1.1),
    headlineLarge: title(base.headlineLarge, Valeurs.texte26, 1.15),
    headlineMedium: title(base.headlineMedium, Valeurs.texte26, 1.15),
    headlineSmall: title(base.headlineSmall, Valeurs.texte26, 1.15),
    titleLarge: title(base.titleLarge, Valeurs.texte20, 1.2),
    titleMedium: text(base.titleMedium, running, weight: FontWeight.w700),
    titleSmall: text(base.titleSmall, Valeurs.texte16, weight: FontWeight.w700),
    bodyLarge: text(base.bodyLarge, running),
    bodyMedium: text(base.bodyMedium, running),
    bodySmall: text(base.bodySmall, Valeurs.texte16, color: Valeurs.couleurTexteSecond),
    labelLarge: text(base.labelLarge, running, weight: FontWeight.w700),
    labelMedium: text(base.labelMedium, Valeurs.texte16, weight: FontWeight.w700),
    labelSmall: text(base.labelSmall, Valeurs.texte14, color: Valeurs.couleurTexteSecond),
  );
}

/// The colour roles of the app: ink on a light background, green for links and actions, dark red for errors. The yellow
/// is no role: only what waits for the person takes it, by name.
ColorScheme appColorScheme() => const ColorScheme(
  brightness: Brightness.light,
  primary: Valeurs.couleurVert,
  onPrimary: Valeurs.couleurSurface,
  primaryContainer: Valeurs.couleurFond,
  onPrimaryContainer: Valeurs.couleurVert,
  secondary: Valeurs.couleurVert,
  onSecondary: Valeurs.couleurSurface,
  secondaryContainer: Valeurs.couleurFond,
  onSecondaryContainer: Valeurs.couleurEncre,
  tertiary: Valeurs.couleurEncre,
  onTertiary: Valeurs.couleurSurface,
  tertiaryContainer: Valeurs.couleurFond,
  onTertiaryContainer: Valeurs.couleurEncre,
  error: Valeurs.couleurErreur,
  onError: Valeurs.couleurSurface,
  errorContainer: Valeurs.couleurSurface,
  onErrorContainer: Valeurs.couleurErreur,
  surface: Valeurs.couleurSurface,
  onSurface: Valeurs.couleurEncre,
  onSurfaceVariant: Valeurs.couleurTexteSecond,
  outline: Valeurs.couleurTexteSecond,
  outlineVariant: Valeurs.couleurFilet,
  shadow: Valeurs.couleurEncre,
  scrim: Valeurs.couleurEncre,
  inverseSurface: Valeurs.couleurEncre,
  onInverseSurface: Valeurs.couleurSurface,
  inversePrimary: Valeurs.couleurSurface,
  surfaceTint: Colors.transparent,
  surfaceDim: Valeurs.couleurFilet,
  surfaceBright: Valeurs.couleurSurface,
  surfaceContainerLowest: Valeurs.couleurSurface,
  surfaceContainerLow: Valeurs.couleurFond,
  surfaceContainer: Valeurs.couleurFond,
  surfaceContainerHigh: Valeurs.couleurFond,
  surfaceContainerHighest: Valeurs.couleurFilet,
);

/// The outline of a button that cannot be used for now: dashed, so that it reads without its colour.
const _impossible = BorderSide(color: Valeurs.couleurTexteSecond, width: 2);

/// The outline of a Material button reached with the keyboard, in ink; nothing after a touch. Drawn on the button: unlike
/// the [FocusRing] of the custom controls, Material would clip a ring around it.
const _focused = BorderSide(color: Valeurs.couleurEncre, width: 3);

bool _reached(Set<WidgetState> states) => states.contains(WidgetState.focused) && FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

final _outlinedOnceReached = WidgetStateProperty.resolveWith((states) => _reached(states) ? _focused : BorderSide.none);

/// The style of the buttons other than the yellow one: [background] and [foreground], outlined in green, dashed on the
/// page background when they cannot be used.
ButtonStyle _buttonStyle(TextTheme text, {required Color background, required Color foreground}) {
  const corners = BorderRadius.all(Radius.circular(Valeurs.coinBouton));
  T whenDisabled<T>(Set<WidgetState> states, T disabled, T enabled) => states.contains(WidgetState.disabled) ? disabled : enabled;
  return ButtonStyle(
    elevation: const WidgetStatePropertyAll(0),
    backgroundColor: WidgetStateProperty.resolveWith((states) => whenDisabled(states, Valeurs.couleurFond, background)),
    foregroundColor: WidgetStateProperty.resolveWith((states) => whenDisabled(states, Valeurs.couleurTexteSecond, foreground)),
    iconColor: WidgetStateProperty.resolveWith((states) => whenDisabled(states, Valeurs.couleurTexteSecond, foreground)),
    overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: 0.12)),
    side: WidgetStateProperty.resolveWith(
      (states) => _reached(states) ? _focused : whenDisabled(states, _impossible, const BorderSide(color: Valeurs.couleurVert, width: 2)),
    ),
    shape: WidgetStateProperty.resolveWith(
      (states) => whenDisabled<OutlinedBorder>(states, const DashedRectangleBorder(borderRadius: corners), const RoundedRectangleBorder(borderRadius: corners)),
    ),
    minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
    padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Valeurs.espace24, vertical: Valeurs.espace8)),
    textStyle: WidgetStatePropertyAll(text.labelLarge?.copyWith(fontSize: Valeurs.texte17, fontWeight: FontWeight.w900, height: 1.2)),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    foregroundBuilder: _cleanBreaks,
  );
}

Widget _cleanBreaks(BuildContext context, Set<WidgetState> states, Widget? child) => CleanBreaks(child: child ?? const SizedBox.shrink());

/// The parts of the theme that follow the size of the text, for the public pages.
ThemeData _withText(ThemeData base, TextTheme text) => base.copyWith(
  textTheme: text,
  appBarTheme: base.appBarTheme.copyWith(titleTextStyle: text.titleLarge),
  filledButtonTheme: FilledButtonThemeData(
    style: _buttonStyle(text, background: Valeurs.couleurVert, foreground: Valeurs.couleurSurface),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: _buttonStyle(text, background: Valeurs.couleurVert, foreground: Valeurs.couleurSurface),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: _buttonStyle(text, background: Valeurs.couleurSurface, foreground: Valeurs.couleurVert),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Valeurs.couleurVert,
      minimumSize: const Size(Valeurs.pageCible, Valeurs.pageCible),
      textStyle: text.labelLarge?.copyWith(height: 1.2),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(Valeurs.coinBouton))),
      foregroundBuilder: _cleanBreaks,
    ).copyWith(side: _outlinedOnceReached),
  ),
  inputDecorationTheme: base.inputDecorationTheme.copyWith(
    hintStyle: text.bodyLarge?.copyWith(color: Valeurs.couleurTexteSecond),
    labelStyle: text.bodyLarge?.copyWith(color: Valeurs.couleurTexteSecond),
    floatingLabelStyle: text.bodyLarge?.copyWith(color: Valeurs.couleurVert),
    helperStyle: text.bodySmall,
    counterStyle: text.labelSmall,
    errorStyle: text.bodySmall?.copyWith(color: Valeurs.couleurErreur, fontWeight: FontWeight.w700),
  ),
  chipTheme: base.chipTheme.copyWith(labelStyle: text.labelMedium),
  snackBarTheme: base.snackBarTheme.copyWith(contentTextStyle: text.bodyMedium?.copyWith(color: Valeurs.couleurSurface)),
  dialogTheme: base.dialogTheme.copyWith(titleTextStyle: text.headlineSmall, contentTextStyle: text.bodyMedium),
);

/// The theme of the public pages on this screen: [base], with the text of a large screen when [wide].
ThemeData publicTheme(ThemeData base, {required bool wide}) => _withText(base, appTextTheme(wide: wide)).copyWith(
  // As large with a mouse as with a finger: Material would shrink the buttons on a computer
  visualDensity: VisualDensity.standard,
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(minimumSize: const Size(48, 48)).copyWith(side: _outlinedOnceReached),
  ),
  // The box itself starts on the edge of the text around it; the whole line can be touched
  checkboxTheme: base.checkboxTheme.copyWith(
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    visualDensity: const VisualDensity(horizontal: VisualDensity.minimumDensity),
  ),
);

/// The theme of the app, from the values of the design system. The Espace guide derives its sober variant from it.
ThemeData appTheme() {
  final scheme = appColorScheme();
  OutlineInputBorder field(Color color, {double width = 2}) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(Valeurs.coinBouton),
    borderSide: BorderSide(color: color, width: width),
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
    fontFamily: Valeurs.policeTexte,
    scaffoldBackgroundColor: Valeurs.couleurFond,
    // The tint of a focused Material control; the custom controls draw a FocusRing instead
    focusColor: Valeurs.couleurVert.withValues(alpha: 0.16),
    canvasColor: Valeurs.couleurSurface,
    dividerColor: Valeurs.couleurFilet,
    dividerTheme: const DividerThemeData(color: Valeurs.couleurFilet, thickness: 1, space: 1),
    iconTheme: const IconThemeData(color: Valeurs.couleurVert, size: 22),
    appBarTheme: const AppBarTheme(
      backgroundColor: Valeurs.couleurSurface,
      foregroundColor: Valeurs.couleurEncre,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Valeurs.couleurSurface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Valeurs.coinBloc)),
    ),
    checkboxTheme: CheckboxThemeData(
      side: const BorderSide(color: Valeurs.couleurTexteSecond, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Valeurs.espace4)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Valeurs.couleurSurface,
      // Hovered, a field stays white: grey, it would read as disabled
      hoverColor: Valeurs.couleurSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: Valeurs.espace16, vertical: Valeurs.espace12),
      // The edge of a field reads at 3:1 at least; the hairlines are for the rows of a list
      border: field(Valeurs.couleurTexteSecond),
      enabledBorder: field(Valeurs.couleurTexteSecond),
      focusedBorder: field(Valeurs.couleurEncre, width: 3),
      errorBorder: field(Valeurs.couleurErreur),
      focusedErrorBorder: field(Valeurs.couleurErreur, width: 3),
      // A help or an error wraps rather than being cut at a phone's width
      helperMaxLines: 6,
      errorMaxLines: 6,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Valeurs.couleurSurface,
      selectedColor: Valeurs.couleurFond,
      side: const BorderSide(color: Valeurs.couleurFilet),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Valeurs.coinBouton)),
      showCheckmark: false,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Valeurs.couleurVert),
    snackBarTheme: const SnackBarThemeData(backgroundColor: Valeurs.couleurEncre),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Valeurs.couleurSurface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Valeurs.coinBloc))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Valeurs.couleurSurface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Valeurs.coinBloc)),
      // Lines one reads easily, on a large screen too
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 560),
    ),
  );
  return _withText(base, appTextTheme());
}
