import 'dart:async';

import 'package:flutter/foundation.dart';

import 'player_provider.dart';

enum SleepMode { off, duration, endOfSong }

class SleepTimerProvider extends ChangeNotifier {
  final PlayerProvider _player;
  Timer? _ticker;
  SleepMode _mode = SleepMode.off;
  Duration _remaining = Duration.zero;
  DateTime? _endAt;
  bool _firing = false;
  int _lastSecs = -1;

  SleepTimerProvider(this._player);

  SleepMode get mode => _mode;
  bool get active => _mode != SleepMode.off;
  Duration get remaining => _remaining;

  void startDuration(Duration d) {
    cancel(notify: false);
    _mode = SleepMode.duration;
    _endAt = DateTime.now().add(d);
    _remaining = d;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void startEndOfSong() {
    cancel(notify: false);
    _mode = SleepMode.endOfSong;
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
    _tick();
    notifyListeners();
  }

  void cancel({bool notify = true}) {
    _ticker?.cancel();
    _ticker = null;
    _mode = SleepMode.off;
    _remaining = Duration.zero;
    _endAt = null;
    _lastSecs = -1;
    if (notify) notifyListeners();
  }

  void _tick() {
    if (_firing) return;
    if (_mode == SleepMode.duration) {
      final left = _endAt!.difference(DateTime.now());
      _remaining = left.isNegative ? Duration.zero : left;
      _notifyIfSecondChanged();
      if (left <= Duration.zero) unawaited(_fire());
    } else if (_mode == SleepMode.endOfSong) {
      final song = _player.currentSong;
      if (song == null) {
        cancel();
        return;
      }
      final speed = _player.speed <= 0 ? 1.0 : _player.speed;
      final leftMs =
          ((song.durationMs - _player.position.inMilliseconds) / speed).round();
      _remaining = Duration(milliseconds: leftMs < 0 ? 0 : leftMs);
      _notifyIfSecondChanged();
      if (leftMs <= 1500) unawaited(_fire());
    }
  }

  void _notifyIfSecondChanged() {
    final secs = _remaining.inSeconds;
    if (secs != _lastSecs) {
      _lastSecs = secs;
      notifyListeners();
    }
  }

  Future<void> _fire() async {
    if (_firing) return;
    _firing = true;
    final fade = _mode == SleepMode.endOfSong
        ? const Duration(milliseconds: 1200)
        : const Duration(seconds: 3);
    _ticker?.cancel();
    _ticker = null;
    try {
      await _player.fadeOutAndPause(fade);
    } finally {
      _firing = false;
      cancel();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
