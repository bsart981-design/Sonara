import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/song_utils.dart';
import '../models/song.dart';
import '../services/artwork_cache.dart';

class PlayerProvider extends ChangeNotifier {
  static const String _kQueue = 'player_queue';
  static const String _kCurrentId = 'player_current_id';
  static const String _kPosition = 'player_position_ms';
  static const String _kShuffle = 'player_shuffle';
  static const String _kLoop = 'player_loop';
  static const String _kSpeed = 'player_speed';
  static const String _kVolume = 'player_volume';
  static const _widgetChannel = MethodChannel('sonara/widgets');

  final SharedPreferences _prefs;
  late final AudioPlayer _player;
  final VoidCallback? onSourceLoaded;
  final List<StreamSubscription<dynamic>> _subs = [];
  Timer? _saveTimer;
  Timer? _fadeTimer;
  int? _countedSongId;
  bool _fadingOut = false;
  int? _widgetArtId;
  int _widgetLastSecond = -1;

  List<Song> _queue = const [];
  int? _index;
  bool _playing = false;
  bool _loading = false;
  bool _shuffle = false;
  LoopMode _loop = LoopMode.off;
  double _speed = 1.0;
  double _volume = 1.0;
  bool _hasError = false;
  int _errorStreak = 0;

  PlayerProvider(
    this._prefs,
    AudioPipeline pipeline, {
    this.onSourceLoaded,
  }) {
    _player = AudioPlayer(audioPipeline: pipeline);

    final savedShuffle = _prefs.getBool(_kShuffle) ?? false;
    final savedLoop = _prefs.getInt(_kLoop) ?? 0;
    final savedSpeed = _prefs.getDouble(_kSpeed) ?? 1.0;
    final savedVolume = _prefs.getDouble(_kVolume) ?? 1.0;
    _volume = savedVolume;

    _subs.addAll([
      _player.currentIndexStream.listen(_onIndex),
      _player.playerStateStream.listen(_onState),
      _player.positionStream.listen(_onPosition),
      _player.shuffleModeEnabledStream.listen((v) {
        _shuffle = v;
        notifyListeners();
      }),
      _player.loopModeStream.listen((v) {
        _loop = v;
        notifyListeners();
      }),
      _player.speedStream.listen((v) {
        _speed = v;
        notifyListeners();
      }),
      _player.volumeStream.listen((v) {
        if (!_fadingOut && _fadeTimer == null) _volume = v;
        notifyListeners();
      }),
      _player.playbackEventStream.listen((_) {}, onError: _onError),
    ]);

    unawaited(_applySavedModes(
      savedShuffle,
      savedLoop,
      savedSpeed,
      savedVolume,
    ));
  }

  // ---- widget ----
  Future<void> _syncWidget() async {
    try {
      final song = currentSong;
      await _prefs.setString('widget_title', song?.title ?? 'SONARA');
      await _prefs.setString(
        'widget_artist',
        (song == null || song.artist == AppStrings.unknownMarker)
            ? 'Unknown artist'
            : song.artist,
      );
      await _prefs.setString(
        'widget_album',
        (song == null || song.album == AppStrings.unknownMarker)
            ? 'SONARA'
            : song.album,
      );
      await _prefs.setBool('widget_playing', _player.playing);
      await _prefs.setInt(
          'widget_position', _player.position.inMilliseconds);
      await _prefs.setInt(
          'widget_duration', _player.duration?.inMilliseconds ?? 0);
      if (song != null && song.id != _widgetArtId) {
        _widgetArtId = song.id;
        final art = await ArtworkCache.instance
            .get(song.albumId, ArtworkType.ALBUM, 300);
        final file = File('${Directory.systemTemp.path}/widget_art.jpg');
        if (art != null && art.isNotEmpty) {
          await file.writeAsBytes(art, flush: true);
          await _prefs.setString('widget_art', file.path);
        } else {
          await _prefs.remove('widget_art');
        }
      }
      await _widgetChannel.invokeMethod('update');
    } catch (e) {
      debugPrint('Widget sync error: $e');
    }
  }

  // ---- state ----
  List<Song> get queue => _queue;
  Song? get currentSong {
    final i = _index;
    if (i == null || i < 0 || i >= _queue.length) return null;
    return _queue[i];
  }

  bool get playing => _playing;
  bool get loading => _loading;
  bool get shuffle => _shuffle;
  LoopMode get loopMode => _loop;
  double get speed => _speed;
  double get volume => _volume;
  bool get hasError => _hasError;

  Stream<Duration> get positionStream => _player.positionStream;
  Duration get position => _player.position;

  void updateSongMeta(int songId, {String? title, String? artist}) {
    var changed = false;
    _queue = _queue.map((s) {
      if (s.id != songId) return s;
      changed = true;
      return s.copyWith(title: title, artist: artist);
    }).toList();
    if (changed) {
      notifyListeners();
      unawaited(_syncWidget());
    }
  }

  // ---- stats ----
  void _countPlay() {
    final song = currentSong;
    if (song == null || _countedSongId == song.id) return;
    _countedSongId = song.id;
    final key = 'stats_play_${song.id}';
    _prefs.setInt(key, (_prefs.getInt(key) ?? 0) + 1);
    _prefs.setInt(
      'stats_plays_total',
      (_prefs.getInt('stats_plays_total') ?? 0) + 1,
    );
  }

  // ---- crossfade ----
  double get _crossfade => _prefs.getDouble('playback_crossfade') ?? 0;

  void _onPosition(Duration pos) {
    if (pos.inSeconds != _widgetLastSecond) {
      _widgetLastSecond = pos.inSeconds;
      unawaited(_syncWidget());
    }
    final cf = _crossfade;
    if (cf <= 0 || !_playing || _loop == LoopMode.one) return;
    final dur = _player.duration;
    if (dur == null || !_player.hasNext) return;
    final remaining = (dur - pos).inMilliseconds / 1000.0;
    if (remaining <= cf && remaining > 0) {
      _fadingOut = true;
      _player.setVolume((_volume * remaining / cf).clamp(0.0, 1.0));
    }
  }

  void _fadeIn() {
    final cf = _crossfade;
    _fadingOut = false;
    _fadeTimer?.cancel();
    _fadeTimer = null;
    if (cf <= 0) {
      _player.setVolume(_volume);
      return;
    }
    const steps = 20;
    var step = 0;
    _player.setVolume(0);
    _fadeTimer = Timer.periodic(
      Duration(milliseconds: (cf * 1000 / steps).round()),
      (timer) {
        step++;
        _player.setVolume((_volume * step / steps).clamp(0.0, 1.0));
        if (step >= steps) {
          timer.cancel();
          _fadeTimer = null;
          _player.setVolume(_volume);
        }
      },
    );
  }

  // ---- internal listeners ----
  void _onIndex(int? i) {
    final changed = i != _index;
    _index = i;
    if (i != null && i >= 0 && i < _queue.length) {
      _prefs.setInt(_kCurrentId, _queue[i].id);
    }
    if (changed) {
      _countedSongId = null;
      if (_playing) {
        _countPlay();
        _fadeIn();
      }
    }
    notifyListeners();
    unawaited(_syncWidget());
  }

  void _onState(PlayerState s) {
    _playing = s.playing;
    _loading = s.processingState == ProcessingState.loading ||
        s.processingState == ProcessingState.buffering;
    if (s.processingState == ProcessingState.ready) {
      _errorStreak = 0;
      _hasError = false;
    }
    if (_playing) {
      _countPlay();
      _saveTimer ??= Timer.periodic(const Duration(seconds: 5), (_) {
        _savePosition();
        _prefs.setInt(
          'stats_seconds_total',
          (_prefs.getInt('stats_seconds_total') ?? 0) + 5,
        );
      });
    } else {
      _saveTimer?.cancel();
      _saveTimer = null;
      _savePosition();
    }
    notifyListeners();
    unawaited(_syncWidget());
  }

  void _onError(Object error, StackTrace stack) {
    _hasError = true;
    _errorStreak++;
    notifyListeners();
    if (_errorStreak <= 5 && _player.hasNext) {
      unawaited(_player.seekToNext());
    }
  }

  void _savePosition() {
    if (_queue.isEmpty) return;
    _prefs.setInt(_kPosition, _player.position.inMilliseconds);
  }

  Future<void> _applySavedModes(
    bool shuffle,
    int loopIndex,
    double speed,
    double volume,
  ) async {
    try {
      await _player.setShuffleModeEnabled(shuffle);
      final loop =
          LoopMode.values[loopIndex.clamp(0, LoopMode.values.length - 1)];
      await _player.setLoopMode(loop);
      await _player.setSpeed(speed);
      await _player.setVolume(volume);
    } catch (_) {}
  }

  AudioSource _sourceFor(Song s) {
    return AudioSource.uri(
      Uri.parse('content://media/external/audio/media/${s.id}'),
      tag: MediaItem(
        id: s.id.toString(),
        title: s.title,
        artist: s.artist == AppStrings.unknownMarker ? null : s.artist,
        album: s.album == AppStrings.unknownMarker ? null : s.album,
        duration: s.duration,
        artUri: Uri.parse(
            'content://media/external/audio/albumart/${s.albumId}'),
      ),
    );
  }

  // ---- public controls ----
  Future<void> playQueue(
    List<Song> songs,
    int index, {
    bool autoPlay = true,
    Duration position = Duration.zero,
  }) async {
    if (songs.isEmpty) return;
    final safe = index.clamp(0, songs.length - 1);
    try {
      if (autoPlay && _queue.isNotEmpty && sameQueue(_queue, songs)) {
        await _player.seek(Duration.zero, index: safe);
        unawaited(_player.play());
        return;
      }
      _queue = List<Song>.of(songs);
      _index = safe;
      _hasError = false;
      _errorStreak = 0;
      _countedSongId = null;
      notifyListeners();
      await _prefs.setStringList(
        _kQueue,
        _queue.map((s) => s.id.toString()).toList(),
      );
      await _prefs.setInt(_kCurrentId, _queue[safe].id);
      await _player.setAudioSources(
        _queue.map(_sourceFor).toList(),
        initialIndex: safe,
        initialPosition: position,
      );
      onSourceLoaded?.call();
      if (autoPlay) unawaited(_player.play());
      unawaited(_syncWidget());
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> togglePlay() async {
    if (_queue.isEmpty) return;
    try {
      if (_player.playing) {
        await _player.pause();
        return;
      }
      if (_player.processingState == ProcessingState.completed) {
        await _player.seek(Duration.zero, index: 0);
      }
      unawaited(_player.play());
    } catch (_) {
      _hasError = true;
      notifyListeners();
    }
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;
    await _player.seekToNext();
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;
    if (_player.position > const Duration(seconds: 3)) {
      await _player.seek(Duration.zero);
    } else {
      await _player.seekToPrevious();
    }
  }

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> setShuffle(bool value) async {
    await _player.setShuffleModeEnabled(value);
    if (value) await _player.shuffle();
    await _prefs.setBool(_kShuffle, value);
  }

  Future<void> cycleRepeat() async {
    final next = switch (_loop) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await _player.setLoopMode(next);
    await _prefs.setInt(_kLoop, next.index);
  }

  Future<void> setSpeed(double value) async {
    await _player.setSpeed(value);
    await _prefs.setDouble(_kSpeed, value);
  }

  Future<void> setVolume(double value) async {
    _volume = value;
    await _player.setVolume(value);
    await _prefs.setDouble(_kVolume, value);
  }

  Future<void> fadeOutAndPause([
    Duration duration = const Duration(seconds: 3),
  ]) async {
    if (!_player.playing) return;
    final original = _volume;
    const steps = 12;
    final stepMs = (duration.inMilliseconds / steps).round();
    try {
      for (var i = 1; i <= steps; i++) {
        await Future<void>.delayed(Duration(milliseconds: stepMs));
        await _player.setVolume(original * (1 - i / steps));
      }
      await _player.pause();
    } finally {
      await _player.setVolume(original);
    }
  }

  Future<void> restore(List<Song> library) async {
    if (_queue.isNotEmpty) return;
    if (!(_prefs.getBool('playback_resume') ?? true)) return;
    final ids = _prefs.getStringList(_kQueue);
    if (ids == null || ids.isEmpty) return;
    final byId = {for (final s in library) s.id: s};
    final songs = <Song>[];
    for (final raw in ids) {
      final song = byId[int.tryParse(raw)];
      if (song != null) songs.add(song);
    }
    if (songs.isEmpty) return;
    final currentId = _prefs.getInt(_kCurrentId);
    var index = songs.indexWhere((s) => s.id == currentId);
    if (index < 0) index = 0;
    final posMs = _prefs.getInt(_kPosition) ?? 0;
    await playQueue(
      songs,
      index,
      autoPlay: false,
      position: Duration(milliseconds: posMs),
    );
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _fadeTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
