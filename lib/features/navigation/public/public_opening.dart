import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/scene.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The top of a page: the words on the left and the scene on the right, standing on what follows; under the words on a
/// phone.
class PublicOpening extends StatelessWidget {
  const PublicOpening({super.key, required this.words, required this.scene});

  final Widget words;
  final Scene? scene;

  @override
  Widget build(BuildContext context) {
    final scene = this.scene;
    if (!PublicLayout.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(top: Valeurs.espace24, bottom: scene != null && scene.height < 120 ? Valeurs.espace12 : Valeurs.espace24),
            child: words,
          ),
          ?scene,
        ],
      );
    }
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: Valeurs.espace48),
      child: words,
    );
    if (scene == null) return text;
    return IntrinsicHeight(
      child: Row(
        children: [
          Expanded(flex: 14, child: text),
          const SizedBox(width: Valeurs.espace48),
          Expanded(
            flex: 9,
            child: Align(
              alignment: Alignment.bottomRight,
              // As high as it asks to be: the scene cannot tell its own height to the row
              child: SizedBox(height: scene.height, child: scene),
            ),
          ),
        ],
      ),
    );
  }
}
