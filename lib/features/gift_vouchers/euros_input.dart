/// The amount in cents typed in euros, e.g. « 12 » or « 12,50 », null when it is not one.
int? parseEuros(String text) {
  final match = RegExp(r'^(\d+)(?:[.,](\d{1,2}))?$').firstMatch(text.trim().replaceAll(' ', '').replaceAll('€', ''));
  if (match == null) return null;
  return int.parse(match.group(1)!) * 100 + int.parse((match.group(2) ?? '0').padRight(2, '0'));
}

/// The euros of [cents] as typed in a field, e.g. « 12 » or « 12,50 ».
String eurosInput(int cents) => cents % 100 == 0 ? '${cents ~/ 100}' : '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')}';
