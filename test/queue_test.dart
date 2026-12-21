import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/utils/song_utils.dart';
import 'package:sonara/models/song.dart';

Song _s(int id) => Song(
      id: id,
      title: 't$id',
      artist: 'a',
      album: 'al',
      albumId: 1,
      artistId: 1,
      path: '/m/$id.mp3',
      durationMs: 60000,
      dateAddedSec: id,
    );

void main() {
  test('sameQueue compares ids and order', () {
    expect(sameQueue([_s(1), _s(2)], [_s(1), _s(2)]), isTrue);
    expect(sameQueue([_s(1), _s(2)], [_s(2), _s(1)]), isFalse);
    expect(sameQueue([_s(1)], [_s(1), _s(2)]), isFalse);
    expect(sameQueue(const [], const []), isTrue);
  });
}
