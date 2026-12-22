import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/eq_presets.dart';

class EqualizerProvider extends ChangeNotifier {
  static const String _kEnabled = 'eq_enabled';
  static const String _kPreset = 'eq_preset';
  static const String _kBase = 'eq_base_gains';
  static const String _kBass = 'eq_bass';
  static const String _kTreble = 'eq_treble';

  final SharedPreferences _prefs;
  final AndroidEqualizer _eq;

  AndroidEqualizerParameters? _params;
  bool _loading = false;
  bool _failed = false;
  bool _enabled = false;
  String _preset = 'normal';
  double _bass = 0;
  double _treble = 0;
  List<double> _base = <double>[];

  EqualizerProvider(this._prefs, this._eq) {
    _enabled = _prefs.getBool(_kEnabled) ?? false;
    _preset = _prefs.getString(_kPreset) ?? 'normal';
    _bass = _prefs.getDouble(_kBass) ?? 0;
    _treble = _prefs.getDouble(_kTreble) ?? 0;
  }

  bool get loaded => _params != null;
  bool get loading => _loading;
  bool get failed => _failed;
  bool get enabled => _enabled;
  String get preset => _preset;
  double get bass => _bass;
  double get treble => _treble;
  double get minDb => _params?.minDecibels ?? -15;
  double get maxDb => _params?.maxDecibels ?? 15;
  int get bandCount => _params?.bands.length ?? 0;
  List<double> get baseGains => List<double>.unmodifiable(_base);

  List<double> get frequencies =>
      _params?.bands.map((b) => b.centerFrequency).toList() ?? <double>[];

  List<double> get currentGains => _params == null
      ? <double>[]
      : effectiveGains(
          base: _base,
          bass: _bass,
          treble: _treble,
          minDb: minDb,
          maxDb: maxDb,
        );

  /// Connects to the platform equalizer. Needs an audio source to be loaded.
  Future<void> ensureLoaded() async {
    if (_params != null || _loading) return;
    _loading = true;
    _failed = false;
    notifyListeners();
    try {
      final p = await _eq.parameters.timeout(const Duration(seconds: 5));
      final n = p.bands.length;
      final saved = _prefs
          .getStringList(_kBase)
          ?.map(double.tryParse)
          .whereType<double>()
          .toList();
      final base = (saved != null && saved.length == n)
          ? saved
          : presetGains(_preset == 'custom' ? 'normal' : _preset, n);
      _base = base
          .map((g) => g.clamp(p.minDecibels, p.maxDecibels).toDouble())
          .toList();
      _params = p;
      await _apply();
    } catch (_) {
      _params = null;
      _failed = true;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> _apply() async {
    final p = _params;
    if (p == null) return;
    final eff = currentGains;
    for (var i = 0; i < p.bands.length && i < eff.length; i++) {
      await p.bands[i].setGain(eff[i]);
    }
    await _eq.setEnabled(_enabled);
  }

  Future<void> _safeApply() async {
    try {
      await _apply();
    } catch (_) {
      // Ignore transient platform errors; state is still saved.
    }
  }

  Future<void> _save() async {
    await _prefs.setString(_kPreset, _preset);
    await _prefs.setStringList(
      _kBase,
      _base.map((g) => g.toString()).toList(),
    );
    await _prefs.setDouble(_kBass, _bass);
    await _prefs.setDouble(_kTreble, _treble);
  }

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();
    await _prefs.setBool(_kEnabled, value);
    await _safeApply();
  }

  Future<void> selectPreset(String name) async {
    final p = _params;
    if (p == null) return;
    _preset = name;
    if (name != 'custom') {
      _base = presetGains(name, p.bands.length)
          .map((g) => g.clamp(p.minDecibels, p.maxDecibels).toDouble())
          .toList();
      _bass = 0;
      _treble = 0;
    }
    notifyListeners();
    await _save();
    await _safeApply();
  }

  Future<void> setBand(int index, double value) async {
    final p = _params;
    if (p == null || index < 0 || index >= _base.length) return;
    _base[index] = value.clamp(p.minDecibels, p.maxDecibels).toDouble();
    _preset = 'custom';
    notifyListeners();
    await _save();
    try {
      await p.bands[index].setGain(currentGains[index]);
    } catch (_) {}
  }

  Future<void> setBass(double value) async {
    _bass = value.clamp(0.0, 1.0).toDouble();
    notifyListeners();
    await _save();
    await _safeApply();
  }

  Future<void> setTreble(double value) async {
    _treble = value.clamp(0.0, 1.0).toDouble();
    notifyListeners();
    await _save();
    await _safeApply();
  }

  Future<void> reset() => selectPreset('normal');
}
