
import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/constants/app_strings.dart';
import 'package:sonara/core/theme/app_theme.dart';
import 'package:sonara/models/playlist.dart';
import 'package:sonara/models/song.dart';

void main() {
  test('there are exactly 8 themes with unique ids', () {
    expect(AppTheme.palettes.length, 8);
    expect(AppTheme.palettes.map((p) => p.id).toSet().length, 8);
  });

  test('paletteAt clamps out-of-range indexes', () {
    expect(AppTheme.paletteAt(-5).id, AppTheme.palettes.first.id);
    expect(AppTheme.paletteAt(99).id, AppTheme.palettes.last.id);
  });

  test('strings exist in both languages', () {
    expect(AppStrings.tr('themes', 'ar'), isNot('themes'));
    expect(AppStrings.tr('themes', 'en'), 'Themes');
  });

  test('Song and Playlist JSON round trip', () {
    const s = Song(
      id: 1,
      title: 't',
      artist: 'a',
      album: 'al',
      albumId: 2,
      artistId: 3,
      path: '/x.mp3',
      durationMs: 1000,
      dateAddedSec: 5,
    );
    expect(Song.fromJson(s.toJson()).title, 't');
    const p = Playlist(id: 'p', name: 'n', songIds: [1, 2]);
    expect(Playlist.fromJson(p.toJson()).songIds, [1, 2]);
  });
}
