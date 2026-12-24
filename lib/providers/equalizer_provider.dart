import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/eq_presets.dart';
import '../models/eq_user_preset.dart';
import '../services/audio_fx_engine.dart';

enum EqStatus { unavailable, off, original, active }

/// Extra loudness (dB) at 100% intensity.
const double kLoudnessMaxDb = 8.0;

class EqualizerProvider extends ChangeNotifier {
  static const String _kEnabled = 'eq_enabled';
  static const String _kPreset = 'eq_preset';
  static const String _kBase = 'eq_base_gains';
  static const String _kPreamp = 'eq_preamp';
  static const String _kBassOn = 'eq_bass_on';
  static const String _kBass = 'eq_bass';
  static const String _kTrebleOn = 'eq_treble_on';
  static const String _kTreble = 'eq_treble';
  static const String _kLoudOn = 'fx_loudness_on';
  static const String _kLoud = 'fx_loudness_amt';
  static const String _kUser = 'eq_user_presets';

  final SharedPreferences _prefs;
  final AudioFxEngine _fx;

  AndroidEqualizerParameters? _params;
  bool _loading = false;
  bool _failed = false;
  bool _loudnessFailed = false;
  bool _enabled = false;
  bool _original = false;
  String _presetId = 'normal';
  List<double> _base = <double>[];
  double _preamp = 0;
  bool _bassOn = false;
  double _bass = 0;
  bool _trebleOn = false;
  double _treble = 0;
  bool _loudOn = false;
  double _loud = 0.5;
  List<EqUserPreset> _userPresets = <EqUserPreset>[];

  EqualizerProvider(this._prefs, this._fx) {
    _enabled = _prefs.getBool(_kEnabled) ?? false;
    _presetId = _prefs.getString(_kPreset) ?? 'normal';
    _preamp = _prefs.getDouble(_kPreamp) ?? 0;
    _bass = _prefs.getDouble(_kBass) ?? 0;
    _bassOn = _prefs.getBool(_kBassOn) ?? _bass > 0;
    _treble = _prefs.getDouble(_kTreble) ?? 0;
    _trebleOn = _prefs.getBool(_kTrebleOn) ?? _treble > 0;
    _loudOn = _prefs.getBool(_kLoudOn) ?? false;
    _loud = _prefs.getDouble(_kLoud) ?? 0.5;
    _userPresets = _readUserPresets();
  }

  // ---- state ----
  bool get loaded => _params != null;
  bool get loading => _loading;
  bool get failed => _failed;
  bool get enabled => _enabled;
  bool get original => _original;
  String get presetId => _presetId;
  double get preamp => _preamp;
  bool get bassOn => _bassOn;
  double get bass => _bass;
  bool get trebleOn => _trebleOn;
  double get treble => _treble;
  bool get loudnessOn => _loudOn;
  double get loudness => _loud;
  bool get loudnessSupported => !_loudnessFailed;
  List<EqUserPreset> get userPresets =>
      List<EqUserPreset>.unmodifiable(_userPresets);

  int get bandCount => _params?.bands.length ?? 0;
  double get deviceMinDb => _params?.minDecibels ?? 0;
  double get deviceMaxDb => _params?.maxDecibels ?? 0;
  double get minDb =>
      math.max(-kEqRangeDb, _params?.minDecibels ?? -kEqRangeDb);
  double get maxDb => math.min(kEqRangeDb, _params?.maxDecibels ?? kEqRangeDb);
  List<double> get baseGains => List<double>.unmodifiable(_base);

  List<double> get frequencies =>
      _params?.bands.map((b) => b.centerFrequency).toList() ?? <double>[];

  EqStatus get status {
    if (_params == null) return EqStatus.unavailable;
    if (!_enabled) return EqStatus.off;
    if (_original) return EqStatus.original;
    return EqStatus.active;
  }

  bool get _engineActive => _enabled && !_original;

  /// Gains actually sent to the equalizer.
  List<double> get currentGains {
    final p = _params;
    if (p == null) return <double>[];
    return effectiveGains(
      base: _base,
      hz: frequencies,
      preamp: _preamp,
      bass: _bassOn ? _bass : 0,
      treble: _trebleOn ? _treble : 0,
      minDb: p.minDecibels,
      maxDb: p.maxDecibels,
    );
  }

  /// Gains used by the curve: flat when the effect is not audible.
  List<double> get curveGains =>
      _engineActive ? currentGains : List<double>.filled(bandCount, 0.0);

  // ---- loading ----
  /// Connects to the platform equalizer. Needs an audio source to be loaded.
  Future<void> ensureLoaded() async {
    if (_params != null || _loading) return;
    _loading = true;
    _failed = false;
    notifyListeners();
    try {
      final p = await _fx.equalizer.parameters.timeout(
        const Duration(seconds: 5),
      );
      final hz = p.bands.map((b) => b.centerFrequency).toList();
      final saved = _prefs
          .getStringList(_kBase)
          ?.map(double.tryParse)
          .whereType<double>()
          .toList();
      final base = (saved != null && saved.length == hz.length)
          ? saved
          : _initialBase(hz);
      _params = p;
      _base = _clampBase(base);
    } catch (_) {
      _params = null;
      _failed = true;
    }
    _loading = false;
    notifyListeners();
    if (_params != null) await _safeApplyAll();
  }

  List<double> _initialBase(List<double> hz) {
    if (_presetId.startsWith('user:')) {
      final u = _findUser(_presetId.substring(5));
      if (u != null) return resampleCurve(u.hz, u.gains, hz);
    }
    if (kEqPresets.containsKey(_presetId)) return presetGains(_presetId, hz);
    return List<double>.filled(hz.length, 0.0);
  }

  List<double> _clampBase(List<double> g) =>
      g.map((v) => v.clamp(minDb, maxDb).toDouble()).toList();

  // ---- engine ----
  Future<void> _applyAll() async {
    final p = _params;
    if (p != null) {
      final eff = currentGains;
      for (var i = 0; i < p.bands.length && i < eff.length; i++) {
        await p.bands[i].setGain(eff[i]);
      }
      await _fx.equalizer.setEnabled(_engineActive);
    }
    await _applyLoudness();
  }

  Future<void> _applyLoudness() async {
    try {
      await _fx.loudness.setTargetGain(_loud * kLoudnessMaxDb);
      await _fx.loudness.setEnabled(_engineActive && _loudOn);
    } catch (_) {
      if (!_loudnessFailed) {
        _loudnessFailed = true;
        notifyListeners();
      }
    }
  }

  Future<void> _safeApplyAll() async {
    try {
      await _applyAll();
    } catch (_) {
      // Ignore transient platform errors; the state is still saved.
    }
  }

  Future<void> _saveState() async {
    await _prefs.setString(_kPreset, _presetId);
    await _prefs.setStringList(
      _kBase,
      _base.map((g) => g.toString()).toList(),
    );
    await _prefs.setDouble(_kPreamp, _preamp);
    await _prefs.setBool(_kBassOn, _bassOn);
    await _prefs.setDouble(_kBass, _bass);
    await _prefs.setBool(_kTrebleOn, _trebleOn);
    await _prefs.setDouble(_kTreble, _treble);
    await _prefs.setBool(_kLoudOn, _loudOn);
    await _prefs.setDouble(_kLoud, _loud);
  }

  // ---- master / compare ----
  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();
    await _prefs.setBool(_kEnabled, value);
    await _safeApplyAll();
  }

  /// true = listen to the original sound (effects bypassed).
  Future<void> setOriginal(bool value) async {
    _original = value;
    notifyListeners();
    await _safeApplyAll();
  }

  // ---- presets ----
  Future<void> selectPreset(String id) async {
    final p = _params;
    if (p == null) return;
    if (id == 'custom') {
      _presetId = 'custom';
    } else if (id.startsWith('user:')) {
      final u = _findUser(id.substring(5));
      if (u == null) return;
      _applyUserPreset(u);
    } else {
      _presetId = id;
      _base = _clampBase(presetGains(id, frequencies));
      _preamp = 0;
      _bassOn = false;
      _bass = 0;
      _trebleOn = false;
      _treble = 0;
    }
    notifyListeners();
    await _saveState();
    await _safeApplyAll();
  }

  Future<void> resetBands() => selectPreset('normal');

  Future<void> resetAll() async {
    _loudOn = false;
    _loud = 0.5;
    await selectPreset('normal');
  }

  Future<void> setBand(int index, double value) async {
    final p = _params;
    if (p == null || index < 0 || index >= _base.length) return;
    _base[index] = value.clamp(minDb, maxDb).toDouble();
    _presetId = 'custom';
    notifyListeners();
    await _saveState();
    try {
      await p.bands[index].setGain(currentGains[index]);
    } catch (_) {}
  }

  Future<void> setPreamp(double value) async {
    _preamp = value.clamp(-kEqRangeDb, kEqRangeDb).toDouble();
    notifyListeners();
    await _saveState();
    await _safeApplyAll();
  }

  Future<void> setBassOn(bool value) async {
    _bassOn = value;
    if (value && _bass == 0) _bass = 0.5;
    notifyListeners();
    await _saveState();
    await _safeApplyAll();
  }

  Future<void> setBass(double value) async {
    _bass = value.clamp(0.0, 1.0).toDouble();
    notifyListeners();
    await _saveState();
    await _safeApplyAll();
  }

  Future<void> setTrebleOn(bool value) async {
    _trebleOn = value;
    if (value && _treble == 0) _treble = 0.5;
    notifyListeners();
    await _saveState();
    await _safeApplyAll();
  }

  Future<void> setTreble(double value) async {
    _treble = value.clamp(0.0, 1.0).toDouble();
    notifyListeners();
    await _saveState();
    await _safeApplyAll();
  }

  Future<void> setLoudnessOn(bool value) async {
    _loudOn = value;
    notifyListeners();
    await _saveState();
    await _applyLoudness();
  }

  Future<void> setLoudness(double value) async {
    _loud = value.clamp(0.0, 1.0).toDouble();
    notifyListeners();
    await _saveState();
    await _applyLoudness();
  }

  // ---- user presets ----
  EqUserPreset? _findUser(String id) {
    for (final p in _userPresets) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _applyUserPreset(EqUserPreset u) {
    _presetId = 'user:${u.id}';
    _base = _clampBase(resampleCurve(u.hz, u.gains, frequencies));
    _preamp = u.preamp;
    _bassOn = u.bassOn;
    _bass = u.bass;
    _trebleOn = u.trebleOn;
    _treble = u.treble;
    _loudOn = u.loudnessOn;
    _loud = u.loudness;
  }

  EqUserPreset _snapshot(String id, String name) => EqUserPreset(
        id: id,
        name: name,
        hz: frequencies,
        gains: List<double>.of(_base),
        preamp: _preamp,
        bassOn: _bassOn,
        bass: _bass,
        trebleOn: _trebleOn,
        treble: _treble,
        loudnessOn: _loudOn,
        loudness: _loud,
      );

  List<EqUserPreset> _readUserPresets() {
    final raw = _prefs.getString(_kUser);
    if (raw == null || raw.isEmpty) return <EqUserPreset>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => EqUserPreset.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return <EqUserPreset>[];
    }
  }

  Future<void> _saveUserPresets() => _prefs.setString(
        _kUser,
        jsonEncode(_userPresets.map((p) => p.toJson()).toList()),
      );

  Future<void> saveUserPreset(String name) async {
    if (_params == null) return;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    _userPresets = [..._userPresets, _snapshot(id, name.trim())];
    _presetId = 'user:$id';
    notifyListeners();
    await _saveUserPresets();
    await _saveState();
  }

  Future<void> updateUserPreset(String id) async {
    final old = _findUser(id);
    if (_params == null || old == null) return;
    _userPresets = [
      for (final p in _userPresets)
        if (p.id == id) _snapshot(id, old.name) else p,
    ];
    _presetId = 'user:$id';
    notifyListeners();
    await _saveUserPresets();
    await _saveState();
  }

  Future<void> renameUserPreset(String id, String name) async {
    _userPresets = [
      for (final p in _userPresets)
        if (p.id == id) p.copyWith(name: name.trim()) else p,
    ];
    notifyListeners();
    await _saveUserPresets();
  }

  Future<void> deleteUserPreset(String id) async {
    _userPresets = _userPresets.where((p) => p.id != id).toList();
    if (_presetId == 'user:$id') _presetId = 'custom';
    notifyListeners();
    await _saveUserPresets();
    await _saveState();
  }
}
