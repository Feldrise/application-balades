import 'package:balade/features/navigation/public/hill.dart';
import 'package:balade/features/navigation/public/public_grid.dart';
import 'package:balade/features/navigation/public/scene.dart';
import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// The top of a page: the words on the left and the scene on the right, standing on what follows; under the words on a
/// phone.
class PublicOpening extends StatelessWidget {
  const PublicOpening({super.key, required this.words, required this.scene, this.onHill = false});

  final Widget words;
  final Scene? scene;

  /// In a [PageTop]: the scene stands on the hill, and the words keep clear of it.
  final bool onHill;

  @override
  Widget build(BuildContext context) {
    final scene = this.scene;
    final clear = onHill ? PageTop.clearance(context) : null;
    if (!PublicLayout.isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: Valeurs.espace24,
              bottom: scene == null ? clear ?? Valeurs.espace24 : (scene.height < 120 ? Valeurs.espace12 : Valeurs.espace24),
            ),
            child: words,
          ),
          ?scene,
        ],
      );
    }
    final text = Padding(
      padding: EdgeInsets.only(top: Valeurs.espace48, bottom: clear ?? Valeurs.espace48),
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
              child: Padding(
                // The living one keeps clear of the top bar
                padding: EdgeInsets.only(top: onHill ? Valeurs.espace24 : 0),
                child: SizedBox(height: scene.height, child: scene),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
