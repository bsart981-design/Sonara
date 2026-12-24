/// A preset saved by the user (all equalizer and effect values).
class EqUserPreset {
  final String id;
  final String name;
  final List<double> hz;
  final List<double> gains;
  final double preamp;
  final bool bassOn;
  final double bass;
  final bool trebleOn;
  final double treble;
  final bool loudnessOn;
  final double loudness;

  const EqUserPreset({
    required this.id,
    required this.name,
    required this.hz,
    required this.gains,
    required this.preamp,
    required this.bassOn,
    required this.bass,
    required this.trebleOn,
    required this.treble,
    required this.loudnessOn,
    required this.loudness,
  });

  EqUserPreset copyWith({String? name}) => EqUserPreset(
        id: id,
        name: name ?? this.name,
        hz: hz,
        gains: gains,
        preamp: preamp,
        bassOn: bassOn,
        bass: bass,
        trebleOn: trebleOn,
        treble: treble,
        loudnessOn: loudnessOn,
        loudness: loudness,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'hz': hz,
        'gains': gains,
        'preamp': preamp,
        'bassOn': bassOn,
        'bass': bass,
        'trebleOn': trebleOn,
        'treble': treble,
        'loudnessOn': loudnessOn,
        'loudness': loudness,
      };

  factory EqUserPreset.fromJson(Map<String, dynamic> j) => EqUserPreset(
        id: j['id'] as String,
        name: j['name'] as String,
        hz: _doubles(j['hz']),
        gains: _doubles(j['gains']),
        preamp: (j['preamp'] as num? ?? 0).toDouble(),
        bassOn: j['bassOn'] as bool? ?? false,
        bass: (j['bass'] as num? ?? 0).toDouble(),
        trebleOn: j['trebleOn'] as bool? ?? false,
        treble: (j['treble'] as num? ?? 0).toDouble(),
        loudnessOn: j['loudnessOn'] as bool? ?? false,
        loudness: (j['loudness'] as num? ?? 0.5).toDouble(),
      );
}

List<double> _doubles(dynamic v) =>
    (v as List<dynamic>).map((e) => (e as num).toDouble()).toList();
