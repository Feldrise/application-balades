/// An email address: something, an @, a domain with a dot, and no space. The API checks it for good: this only spares a
/// round trip, and lets through the addresses the API accepts, e.g. with a + or a long extension.
final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// The error of an email field of the gift vouchers: [whenEmpty] when nothing is typed, null for an email address.
String? emailInputError(String? text, {String whenEmpty = 'Indiquez un email valide.'}) {
  final email = (text ?? '').trim();
  if (email.isEmpty) return whenEmpty;
  return _email.hasMatch(email) ? null : 'Indiquez un email valide.';
}
