import 'package:balade/features/guides/models/guide/guide.dart';
import 'package:balade/features/home/widgets/next_rambles.dart';
import 'package:balade/features/ramble/models/ramble/ramble.dart';
import 'package:balade/features/ramble/public/public_ramble.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a line opens its first session with places left', () {
    final full = _ramble(1, hour: 9, placesLeft: 0);
    final open = _ramble(2, hour: 13, placesLeft: 4);

    expect(sessionToOpen([full, open]).id, 2);
  });

  test('a line of full sessions opens the first one', () {
    expect(sessionToOpen([_ramble(1, hour: 9, placesLeft: 0), _ramble(2, hour: 13, placesLeft: 0)]).id, 1);
  });

  test('sessions in different places make different lines', () {
    final days = rambleDays([_ramble(1, hour: 9), _ramble(2, hour: 13, location: 'Paimpont')]);

    expect(days.length, 2);
  });

  test('sessions with different guides make different lines', () {
    final days = rambleDays([_ramble(1, hour: 9), _ramble(2, hour: 13, guideId: 5)]);

    expect(days.length, 2);
  });

  test('two sessions of the same balade on the same day make one line', () {
    final days = rambleDays([_ramble(1, hour: 9), _ramble(2, hour: 13)]);

    expect(days.single.map((ramble) => ramble.id), [1, 2]);
  });
}

Ramble _ramble(int id, {required int hour, int placesLeft = 8, String location = 'Forêt domaniale de Rennes', int guideId = 2}) => Ramble(
  id,
  title: 'Initiation à la cueillette des champignons',
  type: 'champignons',
  difficulty: 'facile',
  date: DateTime.utc(2027, 1, 9, hour),
  location: location,
  maxParticipants: 10,
  placesLeft: placesLeft,
  guides: [Guide(guideId, firstName: 'Vera', lastName: 'Lorenzetti', email: 'vera@example.com', isActive: true)],
);
