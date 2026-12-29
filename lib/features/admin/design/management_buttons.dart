import 'package:balade/themes/valeurs.dart';
import 'package:flutter/material.dart';

/// [color] while the button can be used; null leaves what the theme says of a button that cannot, or that the
/// keyboard reached.
WidgetStateProperty<T?> _enabled<T>(T value, {bool unlessFocused = false}) =>
    WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.disabled) || (unlessFocused && states.contains(WidgetState.focused)) ? null : value);

const _edge = BorderSide(color: Valeurs.couleurErreur, width: 2);

/// The button that confirms a serious action, as cancelling a balade, in the question that tells its consequence.
final ButtonStyle dangerButtonStyle = ButtonStyle(backgroundColor: _enabled(Valeurs.couleurErreur), side: _enabled(_edge, unlessFocused: true));

/// The button that opens the question of a serious action.
final ButtonStyle dangerOutlinedButtonStyle = ButtonStyle(
  foregroundColor: _enabled(Valeurs.couleurErreur),
  iconColor: _enabled(Valeurs.couleurErreur),
  side: _enabled(_edge, unlessFocused: true),
);
