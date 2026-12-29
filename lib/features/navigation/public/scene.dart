import 'dart:math' as math;

import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// Something alive, cut out of a real photo.
enum Living {
  deer('cerf', 711 / 707),
  chanterelle('chanterelle', 278 / 282),
  wagtail('bergeronnette', 213 / 355);

  const Living(this._name, this.ratio);

  final String _name;

  /// Its width for a height of 1.
  final double ratio;

  String get asset => 'assets/vivant/$_name.webp';
}

/// A pose of the characters, under the name the design system gives it: when a drawing of the illustrator replaces a
/// sketch, its file takes the same name.
enum Pose {
  loupe(420 / 460),
  dos(320 / 500),
  couche(470 / 300);

  const Pose(this.ratio);

  /// Its width for a height of 1.
  final double ratio;

  String get asset => 'assets/personnages/$name.webp';
}

/// A character of the design system, [height] px high, who looks to the right, or to the left when [flipped].
class Character extends StatelessWidget {
  const Character(this.pose, {super.key, required this.height, this.flipped = false});

  final Pose pose;
  final double height;
  final bool flipped;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Transform.flip(
      flipX: flipped,
      child: Image.asset(pose.asset, height: height, width: height * pose.ratio, filterQuality: FilterQuality.medium),
    ),
  );
}

/// The main signature: a small character facing something alive, big and in colour, both standing on the same line. A
/// decoration, never read out. One per page, at the top or in an empty moment; never over a text, in a list or a form.
class Scene extends StatelessWidget {
  const Scene({super.key, required this.living, required this.pose, required this.height, this.alignment = MainAxisAlignment.end});

  final Living living;
  final Pose pose;

  /// The height wanted for the living one; less when the width is missing, so that the scene is never cut.
  final double height;
  final MainAxisAlignment alignment;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = math.min(height, constraints.maxWidth * 0.62);
      return Row(
        mainAxisAlignment: alignment,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Character(pose, height: size * 0.42),
          const SizedBox(width: Valeurs.espace16),
          ExcludeSemantics(
            child: Image.asset(living.asset, height: size, width: size * living.ratio, filterQuality: FilterQuality.medium),
          ),
        ],
      );
    },
  );
}
