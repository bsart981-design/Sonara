import '../../providers/player_provider.dart';

/// Jumps forward/backward inside the current song, clamped to its length.
Future<void> seekBy(PlayerProvider player, Duration delta) {
  final song = player.currentSong;
  if (song == null) return Future<void>.value();
  var target = player.position + delta;
  if (target < Duration.zero) target = Duration.zero;
  if (target > song.duration) target = song.duration;
  return player.seek(target);
}
