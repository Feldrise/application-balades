import 'package:flutter/material.dart';

/// The colours of the A2 charter (« Forêt + Ticket »), drawn from the gift voucher PDF: the single source from which
/// the public theme and the theme of the Espace guide are both built.
abstract final class Charte {
  /// Text.
  static const ink = Color(0xff1c2a1e);

  /// Secondary text.
  static const muted = Color(0xff56665a);

  /// Page background, under white surfaces.
  static const background = Color(0xfff6f8f4);
  static const surface = Colors.white;

  /// Hairlines between rows, borders of fields and panels.
  static const line = Color(0xffd5dfd6);

  /// Shadow green: buttons, links, accent text, and the solid background of the footer only.
  static const shadowGreen = Color(0xff0b6d14);

  /// Dark green of the icons, and of large text only.
  static const iconGreen = Color(0xff0e8c19);

  /// Accent green of the logo oval, top and bottom: the price oval and hairlines, never text.
  static const accentTop = Color(0xff12b515);
  static const accentBottom = Color(0xff1ed45a);
  static const accentGradient = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [accentTop, accentBottom]);

  /// Yellow of the call-to-action button: only to book, to offer and to pay.
  static const yellow = Color(0xffffcb00);

  /// Red of the « À OFFRIR » label, large text only.
  static const giftRed = Color(0xffff1515);

  /// Full balades and errors: dark red on pale pink.
  static const darkRed = Color(0xffb3000c);
  static const palePink = Color(0xffffe4e2);

  /// Background of the gift voucher band and of the ticket-like boxes.
  static const cream = Color(0xfffff6d6);

  /// Pale green of the booking boxes and of selected chips.
  static const paleGreen = Color(0xffe8f3e6);

  /// Ochre of the dashes of the ticket-like boxes.
  static const ochre = Color(0xffd9a400);

  /// Dark ochre of the text on cream: warnings, « à confirmer », « à payer ».
  static const ochreText = Color(0xff6b5200);

  /// The waiting list: dark grey on light grey.
  static const waitingText = Color(0xff3d4a40);
  static const waitingBackground = Color(0xffe9ede8);

  /// Light grey of what can no longer be used, e.g. a gift voucher spent.
  static const spentBackground = Color(0xffeef1ee);

  /// The leaf shadow of the floating panels: green-black at 12 % (8 to 10 % through `withAlpha` for lighter panels).
  static const panelShadow = Color(0x1f0b2a10);

  /// Families of the embedded fonts: Zilla Slab for titles, Lato for the interface (buttons, labels, figures), Lora for
  /// running text.
  static const zillaSlab = 'Zilla Slab';
  static const lato = 'Lato';
  static const lora = 'Lora';
}
