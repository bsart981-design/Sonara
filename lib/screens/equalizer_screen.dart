import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/feature_strings.dart';
import '../core/utils/eq_presets.dart';
import '../providers/equalizer_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});

  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<EqualizerProvider>().ensureLoaded();
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  static String _hz(double f) => f >= 1000
      ? '${(f / 1000).toStringAsFixed(f % 1000 == 0 ? 0 : 1)}k'
      : f.round().toString();

  static const Map<String, IconData> _presetIcons = {
    'normal': Icons.tune,
    'rock': Icons.electric_bolt,
    'pop': Icons.star,
    'jazz': Icons.music_note,
    'classical': Icons.piano,
    'bass': Icons.speaker,
    'vocal': Icons.mic,
    'treble': Icons.graphic_eq,
    'club': Icons.celebration,
    'custom': Icons.settings,
  };

  @override
  Widget build(BuildContext context) {
    final eq = context.watch<EqualizerProvider>();
    final lang = context.watch<SettingsProvider>().language;
    final playing = context.select<PlayerProvider, bool>((p) => p.playing);
    final scheme = Theme.of(context).colorScheme;
    String t(String key) => FeatureStrings.tr(key, lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(t('equalizer'),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (eq.loaded)
            TextButton.icon(
              onPressed: eq.reset,
              icon: const Icon(Icons.restart_alt, size: 18),
              label: Text(t('eq_reset')),
            ),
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
          : AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => ListView(
                padding: const EdgeInsets.only(bottom: 40),
                children: [
                  // ─── Toggle Card ───
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: scheme.primary
                              .withValues(alpha: eq.enabled ? 0.45 : 0.15),
                        ),
                      ),
                      child: SwitchListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16),
                        secondary: Icon(Icons.equalizer,
                            color: eq.enabled
                                ? scheme.primary
                                : scheme.onSurface.withValues(alpha: 0.4)),
                        title: Text(
                          t('eq_on'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        value: eq.enabled,
                        onChanged: eq.setEnabled,
                      ),
                    ),
                  ),

                  // ─── Visualizer + Curve ───
                  Opacity(
                    opacity: eq.enabled ? 1.0 : 0.35,
                    child: IgnorePointer(
                      ignoring: !eq.enabled,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _BarsVisualizer(
                            playing: playing && eq.enabled,
                            color: scheme.primary,
                            controller: _pulse,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            child: SizedBox(
                              height: 120,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _CurvePainter(
                                  gains: eq.currentGains,
                                  minDb: eq.minDb,
                                  maxDb: eq.maxDb,
                                  color: scheme.primary,
                                  glow: eq.enabled,
                                  pulse: _pulse.value,
                                ),
                              ),
                            ),
                          ),

                          // ─── Presets ───
                          _Header(
                            icon: Icons.auto_awesome,
                            text: t('eq_presets'),
                            color: scheme.primary,
                          ),
                          SizedBox(
                            height: 88,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              reverse: lang == 'ar',
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: kEqPresetOrder.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final name = kEqPresetOrder[i];
                                final selected = eq.preset == name;
                                return _PresetCard(
                                  label: t('eq_$name'),
                                  icon: _presetIcons[name] ?? Icons.tune,
                                  selected: selected,
                                  accent: scheme.primary,
                                  onTap: () => eq.selectPreset(name),
                                );
                              },
                            ),
                          ),

                          // ─── Bands ───
                          _Header(
                            icon: Icons.graphic_eq,
                            text: t('eq_bands'),
                            color: scheme.primary,
                          ),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: SizedBox(
                              height: 260,
                              child: Row(
                                children: [
                                  for (var i = 0; i < eq.bandCount; i++)
                                    Expanded(
                                      child: _BandSlider(
                                        value: eq.baseGains[i]
                                            .clamp(eq.minDb, eq.maxDb)
                                            .toDouble(),
                                        min: eq.minDb,
                                        max: eq.maxDb,
                                        freq: _hz(eq.frequencies[i]),
                                        accent: scheme.primary,
                                        onChanged: (v) => eq.setBand(i, v),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),

                          // ─── Bass / Treble ───
                          _Header(
                            icon: Icons.speaker,
                            text: lang == 'ar' ? 'تحكم إضافي' : 'Extras',
                            color: scheme.primary,
                          ),
                          _LabeledSlider(
                            label: t('eq_bass'),
                            icon: Icons.surround_sound,
                            value: eq.bass,
                            accent: scheme.primary,
                            onChanged: eq.setBass,
                          ),
                          _LabeledSlider(
                            label: t('eq_treble'),
                            icon: Icons.high_quality,
                            value: eq.treble,
                            accent: scheme.primary,
                            onChanged: eq.setTreble,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ─────────────────────────────────────────────
// Widgets
// ─────────────────────────────────────────────

class _Header extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _Header(
      {required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _PresetCard({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 82,
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.18)
              : scheme.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? accent : scheme.outline.withValues(alpha: 0.3),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? accent : scheme.onSurface, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                color: selected ? accent : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BandSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final String freq;
  final Color accent;
  final ValueChanged<double> onChanged;

  const _BandSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.freq,
    required this.accent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          '${value.round()} dB',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: accent,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: RotatedBox(
            quarterTurns: 3,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                activeTrackColor: accent,
                inactiveTrackColor: scheme.outline.withValues(alpha: 0.25),
                thumbColor: accent,
                overlayColor: accent.withValues(alpha: 0.15),
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 9),
              ),
              child: Slider(
                min: min,
                max: max,
                value: value,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          freq,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: scheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class _LabeledSlider extends StatelessWidget {
  final String label;
  final IconData icon;
  final double value;
  final Color accent;
  final ValueChanged<double> onChanged;

  const _LabeledSlider({
    required this.label,
    required this.icon,
    required this.value,
    required this.accent,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: scheme.surface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(icon, color: accent, size: 20),
            const SizedBox(width: 10),
            SizedBox(
              width: 90,
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: accent,
                  thumbColor: accent,
                  overlayColor: accent.withValues(alpha: 0.15),
                ),
                child: Slider(value: value, onChanged: onChanged),
              ),
            ),
            SizedBox(
              width: 46,
              child: Text(
                '${(value * 100).round()}%',
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _BarsVisualizer extends StatelessWidget {
  final bool playing;
  final Color color;
  final AnimationController controller;

  const _BarsVisualizer({
    required this.playing,
    required this.color,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: CustomPaint(
        painter: _BarsPainter(
          progress: controller.value,
          color: color,
          active: playing,
        ),
        size: const Size(double.infinity, 70),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  final double progress;
  final Color color;
  final bool active;

  _BarsPainter(
      {required this.progress, required this.color, required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    const barCount = 28;
    final barW = (size.width - (barCount - 1) * 4) / barCount;
    final paint = Paint()
      ..color = active ? color : color.withValues(alpha: 0.25);

    for (var i = 0; i < barCount; i++) {
      final phase = (progress + i * 0.09) % 1.0;
      final wave =
          (math.sin(phase * math.pi * 2) + 1) / 2; // 0..1
      final h = active
          ? (size.height * (0.25 + 0.65 * wave))
          : size.height * 0.18;
      final x = i * (barW + 4);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - h, barW, h),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.progress != progress || old.active != active;
}

class _CurvePainter extends CustomPainter {
  final List<double> gains;
  final double minDb;
  final double maxDb;
  final Color color;
  final bool glow;
  final double pulse;

  _CurvePainter({
    required this.gains,
    required this.minDb,
    required this.maxDb,
    required this.color,
    required this.glow,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final range = (maxDb - minDb) == 0 ? 1.0 : (maxDb - minDb);
    double y(double g) =>
        size.height * 0.1 + size.height * 0.8 * (1 - (g - minDb) / range);

    // Zero line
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

    // fill
    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = color.withValues(alpha: 0.12));

    // glow
    if (glow) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.12 + 0.08 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawPath(path, p);
    }

    // line
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = color,
    );

    // points
    final dot = Paint()..color = color;
    for (final pt in pts) {
      canvas.drawCircle(pt, 4.5, dot);
      canvas.drawCircle(pt, 2, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) => true;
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
