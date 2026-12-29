import 'package:flutter/services.dart';

/// Loads the fonts of the app: without them the tests write in a font of squares, much wider than the words.
Future<void> loadAppFonts() async {
  for (final (family, assets) in [
    ('Lato', ['Lato-Regular', 'Lato-Bold', 'Lato-Black']),
    ('Zilla Slab', ['ZillaSlab-Bold']),
    ('Lucide', ['Lucide']),
  ]) {
    final loader = FontLoader(family);
    for (final asset in assets) {
      loader.addFont(rootBundle.load('assets/fonts/$asset.ttf'));
    }
    await loader.load();
  }
}
