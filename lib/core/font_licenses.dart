import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The embedded fonts and their licence, shipped in assets/fonts/.
const _fontLicenses = {'Lato': 'assets/fonts/OFL-Lato.txt', 'Lucide': 'assets/fonts/LICENSE-Lucide.txt', 'Zilla Slab': 'assets/fonts/OFL-ZillaSlab.txt'};

/// Adds the licences of the embedded fonts to Flutter's licence page and NOTICES.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: family, value: path) in _fontLicenses.entries) {
      yield LicenseEntryWithLineBreaks([family], await rootBundle.loadString(path));
    }
  });
}
