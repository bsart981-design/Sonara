import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/feature_strings.dart';
import '../core/utils/eq_presets.dart';
import '../providers/equalizer_provider.dart';
import '../providers/settings_provider.dart';

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});

  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EqualizerProvider>().ensureLoaded();
    });
  }

  static String _hz(double f) => f >= 1000
      ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)}k'
      : f.round().toString();

  @override
  Widget build(BuildContext context) {
    final eq = context.watch<EqualizerProvider>();
    final lang = context.watch<SettingsProvider>().language;
    final scheme = Theme.of(context).colorScheme;
    String t(String key) => FeatureStrings.tr(key, lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('equalizer')),
        actions: [
          if (eq.loaded)
            TextButton(onPressed: eq.reset, child: Text(t('eq_reset'))),
        ],
      ),
      body: !eq.loaded
          ? _Unavailable(
              loading: eq.loading,
              failed: eq.failed,
              message: t('eq_unavailable'),
              failedMessage: t('eq_failed'),
              retryLabel: t('eq_retry'),
              onRetry: eq.ensureLoaded,
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                SwitchListTile(
                  title: Text(
                    t('eq_on'),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  value: eq.enabled,
                  onChanged: eq.setEnabled,
                ),
                Opacity(
                  opacity: eq.enabled ? 1.0 : 0.4,
                  child: IgnorePointer(
                    ignoring: !eq.enabled,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(
                            height: 110,
                            width: double.infinity,
                            child: CustomPaint(
                              painter: _CurvePainter(
                                gains: eq.currentGains,
                                minDb: eq.minDb,
                                maxDb: eq.maxDb,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                        ),
                        _Header(t('eq_presets')),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              for (final name in kEqPresetOrder)
                                ChoiceChip(
                                  label: Text(t('eq_$name')),
                                  selected: eq.preset == name,
                                  onSelected: (_) => eq.selectPreset(name),
                                ),
                            ],
                          ),
                        ),
                        _Header(t('eq_bands')),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: SizedBox(
                            height: 250,
                            child: Row(
                              children: [
                                for (var i = 0; i < eq.bandCount; i++)
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(
                                          '${eq.baseGains[i].round()} dB',
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                        Expanded(
                                          child: RotatedBox(
                                            quarterTurns: 3,
                                            child: Slider(
                                              min: eq.minDb,
                                              max: eq.maxDb,
                                              value: eq.baseGains[i]
                                                  .clamp(eq.minDb, eq.maxDb)
                                                  .toDouble(),
                                              onChanged: (v) =>
                                                  eq.setBand(i, v),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          _hz(eq.frequencies[i]),
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        _LabeledSlider(
                          label: t('eq_bass'),
                          value: eq.bass,
                          onChanged: eq.setBass,
                        ),
                        _LabeledSlider(
                          label: t('eq_treble'),
                          value: eq.treble,
                          onChanged: eq.setTreble,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;

  const _Header(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  const _LabeledSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Slider(value: value, onChanged: onChanged)),
          SizedBox(
            width: 40,
            child: Text('${(value * 100).round()}%',
                textAlign: TextAlign.end),
          ),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  final bool loading;
  final bool failed;
  final String message;
  final String failedMessage;
  final String retryLabel;
  final VoidCallback onRetry;

  const _Unavailable({
    required this.loading,
    required this.failed,
    required this.message,
    required this.failedMessage,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: loading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.equalizer, size: 64, color: scheme.primary),
                  const SizedBox(height: 16),
                  Text(message, textAlign: TextAlign.center),
                  if (failed) ...[
                    const SizedBox(height: 8),
                    Text(failedMessage, textAlign: TextAlign.center),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(onPressed: onRetry, child: Text(retryLabel)),
                ],
              ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  final List<double> gains;
  final double minDb;
  final double maxDb;
  final Color color;

  _CurvePainter({
    required this.gains,
    required this.minDb,
    required this.maxDb,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final range = (maxDb - minDb) == 0 ? 1.0 : (maxDb - minDb);
    double y(double g) =>
        size.height * 0.1 + size.height * 0.8 * (1 - (g - minDb) / range);

    canvas.drawLine(
      Offset(0, y(0)),
      Offset(size.width, y(0)),
      Paint()
        ..color = color.withValues(alpha: 0.25)
        ..strokeWidth = 1,
    );
    if (gains.length < 2) return;

    final pts = <Offset>[
      for (var i = 0; i < gains.length; i++)
        Offset(size.width * i / (gains.length - 1), y(gains[i])),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final cx = (a.dx + b.dx) / 2;
      path.cubicTo(cx, a.dy, cx, b.dy, b.dx, b.dy);
    }
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()..color = color.withValues(alpha: 0.12),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) => true;
}
