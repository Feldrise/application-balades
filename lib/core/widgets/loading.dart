import 'package:flutter/material.dart';

/// Something on its way: the only turning ring of the app, that a screen reader calls « Chargement ». It stands still
/// when the device asks for fewer animations.
class Loading extends StatelessWidget {
  const Loading({super.key}) : size = null;

  /// At the size of an icon, in a button or beside a filter.
  const Loading.small({super.key}) : size = 18;

  final double? size;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'Chargement',
    child: ExcludeSemantics(
      child: SizedBox.square(
        dimension: size ?? 36,
        child: CircularProgressIndicator(
          // Three quarters of a ring, as if stopped on its way
          value: MediaQuery.disableAnimationsOf(context) ? 0.75 : null,
          strokeWidth: size == null ? 4 : 2,
        ),
      ),
    ),
  );
}
