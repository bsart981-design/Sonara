import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../services/player_service.dart';

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});

  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  final svc = PlayerService.instance;
  Future<AndroidEqualizerParameters>? _params;
  double _boost = 0;

  static const Map<String, List<double>> presets = {
    'Flat': [0, 0, 0, 0, 0],
    'Bass Boost': [5, 3, 0, 0, 0],
    'Rock': [4, 2, -2, 2, 4],
    'Pop': [-1, 2, 4, 2, -1],
    'Vocal': [-2, 0, 4, 3, 0],
    'Electronic': [4, 2, 0, 3, 4],
  };

  @override
  void initState() {
    super.initState();
    if (svc.currentSong != null) {
      _params = svc.equalizer.parameters;
    }
  }

  Future<void> _apply(List<double> preset, AndroidEqualizerParameters p) async {
    await svc.equalizer.setEnabled(true);
    final n = p.bands.length;
    for (var i = 0; i < n; i++) {
      final idx = ((i * preset.length) / n).floor().clamp(0, preset.length - 1);
      final g = preset[idx.toInt()]
          .clamp(p.minDecibels, p.maxDecibels)
          .toDouble();
      await p.bands[i].setGain(g);
    }
  }

  String _freq(double f) {
    if (f >= 1000) {
      final k = f / 1000;
      return '${k.toStringAsFixed(k == k.roundToDouble() ? 0 : 1)}k';
    }
    return f.round().toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equalizer'),
        actions: [
          StreamBuilder<bool>(
            stream: svc.equalizer.enabledStream,
            initialData: svc.equalizer.enabled,
            builder: (c, s) => Switch(
              value: s.data ?? false,
              onChanged: svc.equalizer.setEnabled,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _params == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Play a song first, then open the equalizer.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : FutureBuilder<AndroidEqualizerParameters>(
              future: _params,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const Center(
                    child: Text('Equalizer is not available on this device'),
                  );
                }
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final params = snap.data!;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: presets.entries
                          .map((e) => ActionChip(
                                label: Text(e.key),
                                onPressed: () => _apply(e.value, params),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: params.bands.map((band) {
                        return Expanded(
                          child: StreamBuilder<double>(
                            stream: band.gainStream,
                            initialData: band.gain,
                            builder: (c, s) {
                              final gain = (s.data ?? 0)
                                  .clamp(params.minDecibels, params.maxDecibels)
                                  .toDouble();
                              return Column(
                                children: [
                                  Text('${gain.toStringAsFixed(0)} dB',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall),
                                  SizedBox(
                                    height: 220,
                                    child: RotatedBox(
                                      quarterTurns: 3,
                                      child: Slider(
                                        min: params.minDecibels,
                                        max: params.maxDecibels,
                                        value: gain,
                                        onChanged: band.setGain,
                                      ),
                                    ),
                                  ),
                                  Text(_freq(band.centerFrequency)),
                                ],
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Volume boost',
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                            Slider(
                              min: 0,
                              max: 5,
                              divisions: 10,
                              value: _boost,
                              label: '${_boost.toStringAsFixed(1)} dB',
                              onChanged: (v) {
                                setState(() => _boost = v);
                                svc.loudness.setEnabled(v > 0);
                                svc.loudness.setTargetGain(v);
                              },
                            ),
                            Text(
                              'High values may cause distortion on some speakers.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
