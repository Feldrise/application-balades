/// Cuts the words of [text] that are wider than the [room], as « Réservations » in a title with a large text on a phone:
/// between two syllables with a hyphen, and an address before its « @ » or a dot, or after a slash or a dash, with
/// nothing added to it. The other words are left to the lines of the text. [widthOf] measures a piece of it.
String breakWords(String text, {required double room, required double Function(String piece) widthOf}) {
  bool fits(String piece) => widthOf(piece) <= room;
  return text.splitMapJoin(RegExp(r'[^ \n]+'), onMatch: (match) => fits(match[0]!) ? match[0]! : _broken(match[0]!, fits));
}

final _address = RegExp(r'@|/|[a-zA-Z0-9]\.[a-zA-Z]');
final _letter = RegExp(r'[a-zà-öø-ÿœ]');
const _vowels = 'aeiouyàâäéèêëîïôöùûüÿœæ';

/// Two consonants said as one, never parted.
const _pairs = {'ch', 'ph', 'th', 'gn', 'qu', 'gu', 'bl', 'br', 'cl', 'cr', 'dr', 'fl', 'fr', 'gl', 'gr', 'pl', 'pr', 'tr', 'vr'};

String _broken(String word, bool Function(String piece) fits) {
  final address = _address.hasMatch(word);
  // Where the word can be cut, and what shows the cut
  final cuts = <int, String>{
    for (var i = 1; i < word.length; i++)
      if (address ? (word[i] == '@' || word[i] == '.' || '/-_'.contains(word[i - 1])) : word[i - 1] == '-')
        i: ''
      else if (!address && _startsSyllable(word.toLowerCase(), i))
        i: '-',
  };
  final pieces = StringBuffer();
  var start = 0;
  while (!fits(word.substring(start))) {
    int? end;
    for (final MapEntry(key: cut, value: mark) in cuts.entries) {
      if (cut > start && fits(word.substring(start, cut) + mark)) end = cut;
    }
    var mark = cuts[end] ?? '';
    if (end == null) {
      // No good place in so little room: as many letters as it takes
      mark = address ? '' : '-';
      for (var i = start + 1; i < word.length && fits(word.substring(start, i) + mark); i++) {
        end = i;
      }
      if (end == null) break;
    }
    pieces.write('${word.substring(start, end)}$mark\n');
    start = end;
  }
  return '$pieces${word.substring(start)}';
}

/// Whether a syllable of the lower case [word] starts at [i], with enough of the word on both sides for each to be said.
/// No cut before an « x », that belongs to both.
bool _startsSyllable(String word, int i) {
  bool letter(int at) => at >= 0 && at < word.length && _letter.hasMatch(word[at]);
  bool vowel(int at) => letter(at) && _vowels.contains(word[at]);
  if (!letter(i - 2) || !letter(i - 1) || !letter(i + 1) || !letter(i + 2) || vowel(i)) return false;
  if (word[i] == 'x' || _pairs.contains(word.substring(i - 1, i + 1))) return false;
  final starts = vowel(i + 1) || (_pairs.contains(word.substring(i, i + 2)) && vowel(i + 2));
  // Nothing said before, or a mute end after
  final before = word.substring(0, i).split(RegExp(r'[^a-zà-öø-ÿœ]')).last;
  final after = word.substring(i).split(RegExp(r'[^a-zà-öø-ÿœ]')).first;
  return starts && before.split('').any(_vowels.contains) && !RegExp(r'^[^aeiouyàâäéèêëîïôöùûüÿœæ]+e(s|nt)?$').hasMatch(after);
}
