import 'dart:math' as math;
import 'package:flutter/material.dart';

enum VisualizerType {
  classicBars, mirrorBars, dotMatrix, smoothWave, oscilloscope,
  ribbonWave, circularSpectrum, radialSpectrum, pulseRings,
  particleField, auroraWaves, spectrogram, verticalWaveform,
  horizontalWaveform, dualWave, neonEqualizer, liquidWave,
  frequencyMountain, circularRings, floatingBars,
}

extension VisualizerTypeX on VisualizerType {
  String get label => switch (this) {
        VisualizerType.classicBars => 'Classic Bars',
        VisualizerType.mirrorBars => 'Mirror Bars',
        VisualizerType.dotMatrix => 'Dot Matrix',
        VisualizerType.smoothWave => 'Smooth Wave',
        VisualizerType.oscilloscope => 'Oscilloscope',
        VisualizerType.ribbonWave => 'Ribbon Wave',
        VisualizerType.circularSpectrum => 'Circular Spectrum',
        VisualizerType.radialSpectrum => 'Radial Spectrum',
        VisualizerType.pulseRings => 'Pulse Rings',
        VisualizerType.particleField => 'Particle Field',
        VisualizerType.auroraWaves => 'Aurora Waves',
        VisualizerType.spectrogram => 'Spectrogram',
        VisualizerType.verticalWaveform => 'Vertical Waveform',
        VisualizerType.horizontalWaveform => 'Horizontal Waveform',
        VisualizerType.dualWave => 'Dual Wave',
        VisualizerType.neonEqualizer => 'Neon Equalizer',
        VisualizerType.liquidWave => 'Liquid Wave',
        VisualizerType.frequencyMountain => 'Frequency Mountain',
        VisualizerType.circularRings => 'Circular Rings',
        VisualizerType.floatingBars => 'Floating Bars',
      };
}

class AudioVisualizer extends StatefulWidget {
  final VisualizerType type;
  final Color color;
  final bool playing;
  final double height;
  const AudioVisualizer({
    super.key,
    this.type = VisualizerType.classicBars,
    required this.color,
    this.playing = true,
    this.height = 90,
  });

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void initState() {
    super.initState();
    if (widget.playing) _c.repeat();
  }

  @override
  void didUpdateWidget(AudioVisualizer old) {
    super.didUpdateWidget(old);
    if (widget.playing && !_c.isAnimating) _c.repeat();
    if (!widget.playing && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => CustomPaint(
          painter: _Painter(widget.type, widget.color, _c.value * math.pi * 2),
        ),
      ),
    );
  }
}

class _Painter extends CustomPainter {
  final VisualizerType type;
  final Color color;
  final double t;
  _Painter(this.type, this.color, this.t);

  double v(int i, [double speed = 1]) {
    final x = (math.sin(t * 2 * speed + i * 0.55) +
            math.sin(t * 3.7 * speed + i * 1.3) +
            math.sin(t * 1.3 * speed - i * 0.3)) /
        3;
    return 0.15 + 0.85 * (0.5 + 0.5 * x);
  }

  Paint p([double a = 1]) => Paint()
    ..color = color.withValues(alpha: a)
    ..style = PaintingStyle.fill;
  Paint s(double w, [double a = 1]) => Paint()
    ..color = color.withValues(alpha: a)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height;
    final mid = Offset(w / 2, h / 2);
    switch (type) {
      case VisualizerType.classicBars:
      case VisualizerType.neonEqualizer:
      case VisualizerType.floatingBars:
        const n = 28;
        final bw = w / n;
        for (var i = 0; i < n; i++) {
          final bh = h * v(i) * 0.92;
          final top = type == VisualizerType.floatingBars
              ? (h - bh) / 2
              : h - bh;
          if (type == VisualizerType.neonEqualizer) {
            c.drawRRect(
                RRect.fromRectAndRadius(
                    Rect.fromLTWH(i * bw + 2, top, bw - 4, bh),
                    const Radius.circular(4)),
                p(0.35)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
          }
          c.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(i * bw + 2, top, bw - 4, bh),
                  const Radius.circular(4)),
              p());
        }
      case VisualizerType.mirrorBars:
      case VisualizerType.dualWave:
        const n = 28;
        final bw = w / n;
        for (var i = 0; i < n; i++) {
          final bh = h / 2 * v(i);
          c.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH(i * bw + 2, h / 2 - bh, bw - 4, bh * 2),
                  const Radius.circular(4)),
              p());
        }
      case VisualizerType.dotMatrix:
        const cols = 24, rows = 6;
        for (var i = 0; i < cols; i++) {
          final lit = (v(i) * rows).ceil();
          for (var j = 0; j < rows; j++) {
            c.drawCircle(
                Offset((i + 0.5) * w / cols, h - (j + 0.5) * h / rows),
                3,
                p(j < lit ? 1 : 0.15));
          }
        }
      case VisualizerType.smoothWave:
      case VisualizerType.liquidWave:
      case VisualizerType.horizontalWaveform:
        final path = Path();
        for (var x = 0.0; x <= w; x += 4) {
          final y = h / 2 +
              math.sin(x / w * math.pi * 4 + t * 2) * h * 0.32 * v((x / 20).floor());
          x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        if (type == VisualizerType.liquidWave) {
          final fill = Path.from(path)
            ..lineTo(w, h)
            ..lineTo(0, h)
            ..close();
          c.drawPath(fill, p(0.3));
        }
        c.drawPath(path, s(3));
      case VisualizerType.oscilloscope:
        final path = Path();
        for (var x = 0.0; x <= w; x += 3) {
          final y = h / 2 +
              (math.sin(x / 9 + t * 6) + math.sin(x / 23 - t * 4)) * h * 0.18;
          x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
        }
        c.drawPath(path, s(2));
      case VisualizerType.ribbonWave:
      case VisualizerType.auroraWaves:
        for (var k = 0; k < 4; k++) {
          final path = Path();
          for (var x = 0.0; x <= w; x += 4) {
            final y = h / 2 +
                math.sin(x / w * math.pi * 3 + t * 2 + k) * h * (0.12 + k * 0.07);
            x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
          }
          c.drawPath(path, s(6 - k.toDouble(), 0.75 - k * 0.15));
        }
      case VisualizerType.circularSpectrum:
      case VisualizerType.radialSpectrum:
        const n = 48;
        final r0 = h * 0.22;
        for (var i = 0; i < n; i++) {
          final a = i / n * math.pi * 2 + t * 0.2;
          final r1 = r0 + h * 0.26 * v(i);
          c.drawLine(mid + Offset(math.cos(a), math.sin(a)) * r0,
              mid + Offset(math.cos(a), math.sin(a)) * r1, s(3));
        }
        c.drawCircle(mid, r0 * 0.8, s(2, 0.6));
      case VisualizerType.pulseRings:
      case VisualizerType.circularRings:
        for (var k = 0; k < 5; k++) {
          final r = h * 0.08 + k * h * 0.09 + math.sin(t * 3 - k) * 4;
          c.drawCircle(mid, r, s(3, 1 - k * 0.18));
        }
        c.drawCircle(mid, 6 + v(0) * 6, p());
      case VisualizerType.particleField:
        for (var i = 0; i < 70; i++) {
          final x = (i * 37.7 + t * 30 * (1 + i % 5)) % w;
          final y = h / 2 + math.sin(i * 2.3 + t * 2) * h * 0.38 * v(i % 20);
          c.drawCircle(Offset(x, y), 1.5 + v(i) * 2.5, p(0.4 + v(i) * 0.6));
        }
      case VisualizerType.spectrogram:
        const cols = 36, rows = 8;
        for (var i = 0; i < cols; i++) {
          for (var j = 0; j < rows; j++) {
            final a = v(i + j * 3, 0.7) * (1 - j / rows);
            c.drawRect(
                Rect.fromLTWH(i * w / cols + 1, h - (j + 1) * h / rows + 1,
                    w / cols - 2, h / rows - 2),
                p(a.clamp(0.05, 1)));
          }
        }
      case VisualizerType.verticalWaveform:
        const n = 24;
        for (var i = 0; i < n; i++) {
          final bw = w * 0.7 * v(i);
          c.drawRRect(
              RRect.fromRectAndRadius(
                  Rect.fromLTWH((w - bw) / 2, i * h / n + 1, bw, h / n - 2),
                  const Radius.circular(4)),
              p());
        }
      case VisualizerType.frequencyMountain:
        final path = Path()..moveTo(0, h);
        const n = 28;
        for (var i = 0; i < n; i++) {
          path.lineTo((i + 0.5) * w / n, h - h * 0.9 * v(i));
        }
        path
          ..lineTo(w, h)
          ..close();
        c.drawPath(path, p(0.45));
        c.drawPath(path, s(2));
    }
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.t != t || old.type != type || old.color != color;
}
