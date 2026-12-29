import 'package:flutter/widgets.dart' show IconData;

/// The icons of the app: Lucide (https://lucide.dev), at the regular stroke. Each one is a constant so that the build keeps only
/// the glyphs used here from the font (`assets/fonts/Lucide.ttf`, taken from the package lucide_icons_flutter 4.0.5).
///
/// The package itself is not a dependency: it also ships six other weights, over 3 MB that a web build cannot drop and
/// that a browser downloads before the first frame. To add an icon: its name and its code point, from the
/// `codepoints.json` of the package.
abstract final class LucideIcons {
  static const _family = 'Lucide';

  static const arrowDown = IconData(0xe042, fontFamily: _family);
  static const arrowLeft = IconData(0xe048, fontFamily: _family);
  static const arrowLeftRight = IconData(0xe24a, fontFamily: _family);
  static const arrowUp = IconData(0xe04a, fontFamily: _family);
  static const award = IconData(0xe04f, fontFamily: _family);
  static const badgeCheck = IconData(0xe241, fontFamily: _family);
  static const ban = IconData(0xe051, fontFamily: _family);
  static const banknote = IconData(0xe052, fontFamily: _family);
  static const bell = IconData(0xe059, fontFamily: _family);
  static const bird = IconData(0xe3c5, fontFamily: _family);
  static const calendar = IconData(0xe063, fontFamily: _family);
  static const calendarCheck = IconData(0xe2b7, fontFamily: _family);
  static const calendarDays = IconData(0xe2b9, fontFamily: _family);
  static const calendarX = IconData(0xe2be, fontFamily: _family);
  static const check = IconData(0xe06c, fontFamily: _family);
  static const chevronDown = IconData(0xe06d, fontFamily: _family);
  static const chevronLeft = IconData(0xe06e, fontFamily: _family);
  static const chevronRight = IconData(0xe06f, fontFamily: _family);
  static const circle = IconData(0xe076, fontFamily: _family);
  static const circleAlert = IconData(0xe077, fontFamily: _family);
  static const circleCheck = IconData(0xe226, fontFamily: _family);
  static const circleDot = IconData(0xe345, fontFamily: _family);
  static const circleUser = IconData(0xe461, fontFamily: _family);
  static const clipboardList = IconData(0xe086, fontFamily: _family);
  static const clock = IconData(0xe087, fontFamily: _family);
  static const cloudCheck = IconData(0xe66e, fontFamily: _family);
  static const cloudOff = IconData(0xe08d, fontFamily: _family);
  static const cloudUpload = IconData(0xe091, fontFamily: _family);
  static const compass = IconData(0xe09b, fontFamily: _family);
  static const copy = IconData(0xe09e, fontFamily: _family);
  static const creditCard = IconData(0xe0aa, fontFamily: _family);
  static const download = IconData(0xe0b2, fontFamily: _family);
  static const ellipsis = IconData(0xe0b6, fontFamily: _family);
  static const euro = IconData(0xe0b8, fontFamily: _family);
  static const externalLink = IconData(0xe0b9, fontFamily: _family);
  static const fileText = IconData(0xe0cc, fontFamily: _family);
  static const flower2 = IconData(0xe2d4, fontFamily: _family);
  static const gift = IconData(0xe0e1, fontFamily: _family);
  static const globe = IconData(0xe0e8, fontFamily: _family);
  static const graduationCap = IconData(0xe234, fontFamily: _family);
  static const history = IconData(0xe1f5, fontFamily: _family);
  static const hourglass = IconData(0xe296, fontFamily: _family);
  static const house = IconData(0xe0f5, fontFamily: _family);
  static const info = IconData(0xe0f9, fontFamily: _family);
  static const link2 = IconData(0xe103, fontFamily: _family);
  static const link2Off = IconData(0xe104, fontFamily: _family);
  static const lock = IconData(0xe10b, fontFamily: _family);
  static const logIn = IconData(0xe10d, fontFamily: _family);
  static const mail = IconData(0xe10f, fontFamily: _family);
  static const mapPin = IconData(0xe111, fontFamily: _family);
  static const menu = IconData(0xe115, fontFamily: _family);
  static const minus = IconData(0xe11c, fontFamily: _family);
  static const mountain = IconData(0xe231, fontFamily: _family);
  static const pawPrint = IconData(0xe4f5, fontFamily: _family);
  static const pencil = IconData(0xe1f9, fontFamily: _family);
  static const phone = IconData(0xe133, fontFamily: _family);
  static const plus = IconData(0xe13d, fontFamily: _family);
  static const receiptText = IconData(0xe5ac, fontFamily: _family);
  static const refreshCw = IconData(0xe145, fontFamily: _family);
  static const save = IconData(0xe14d, fontFamily: _family);
  static const search = IconData(0xe151, fontFamily: _family);
  static const searchX = IconData(0xe4ad, fontFamily: _family);
  static const send = IconData(0xe152, fontFamily: _family);
  static const settings = IconData(0xe154, fontFamily: _family);
  static const slidersHorizontal = IconData(0xe29a, fontFamily: _family);
  static const sprout = IconData(0xe1eb, fontFamily: _family);
  static const star = IconData(0xe176, fontFamily: _family);
  static const starHalf = IconData(0xe20b, fontFamily: _family);
  static const trash2 = IconData(0xe18e, fontFamily: _family);
  static const treePine = IconData(0xe2f4, fontFamily: _family);
  static const trees = IconData(0xe2f5, fontFamily: _family);
  static const triangleAlert = IconData(0xe193, fontFamily: _family);
  static const upload = IconData(0xe19e, fontFamily: _family);
  static const user = IconData(0xe19f, fontFamily: _family);
  static const users = IconData(0xe1a4, fontFamily: _family);
  static const x = IconData(0xe1b2, fontFamily: _family);
}
