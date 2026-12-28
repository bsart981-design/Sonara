import 'dart:math' as math;
import 'package:flutter/material.dart';

enum VisualizerType {
  bars('Bars'), wave('Wave'), spectrum('Spectrum'), circle('Circle'),
  dots('Dots'), pulse('Pulse'), mirror('Mirror'), blocks('Blocks');
  final String label;
  const VisualizerType(this.label);
}

class AudioVisualizer extends StatefulWidget {
  final VisualizerType type;
  final Color color;
  final bool playing;
  final double progress;
  final double height;
  const AudioVisualizer({super.key, this.type = VisualizerType.bars,
    this.color = Colors.white, this.playing = true,
    this.progress = 1, this.height = 80});
  @override
  State<AudioVisualizer> createState() => _S();
}

class _S extends State<AudioVisualizer> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
  }
  @override
  void dispose() { c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return SizedBox(height: widget.height, width: double.infinity,
      child: AnimatedBuilder(animation: c, builder: (context, _) =>
        CustomPaint(painter: _P(widget.type, widget.color,
          widget.playing ? c.value * 6.283 : 0.8, widget.progress.clamp(0.0, 1.0)))));
  }
}

class _P extends CustomPainter {
  final VisualizerType type;
  final Color color;
  final double time;
  final double progress;
  const _P(this.type, this.color, this.time, this.progress);

  double lv(int i, int n) {
    final a = math.sin(time * 2 + i * 0.55).abs();
    final b = math.sin(time * 3.7 + i * 1.3).abs();
    return (0.15 + 0.7 * (a + b) / 2).clamp(0.08, 1.0);
  }
  Color col(double x, Size s) =>
      color.withValues(alpha: x <= s.width * progress ? 1 : 0.25);

  @override
  void paint(Canvas cv, Size s) {
    if (type == VisualizerType.wave) return wave(cv, s);
    if (type == VisualizerType.circle) return circle(cv, s);
    if (type == VisualizerType.pulse) return pulse(cv, s);
    if (type == VisualizerType.dots || type == VisualizerType.blocks) {
      return grid(cv, s);
    }
    bars(cv, s);
  }

  void bars(Canvas cv, Size s) {
    const n = 32;
    final step = s.width / n;
    for (var i = 0; i < n; i++) {
      final h = s.height * lv(i, n) * 0.95;
      final x = i * step + step * 0.22;
      final top = type == VisualizerType.mirror ? (s.height - h) / 2 : s.height - h;
      cv.drawRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(x, top, step * 0.56, h), const Radius.circular(8)),
        Paint()..color = col(x, s));
    }
  }

  void wave(Canvas cv, Size s) {
    final p = Path();
    for (var x = 0.0; x <= s.width; x += 3) {
      final t = x / s.width;
      final y = s.height / 2 + math.sin(t * 18.8 + time * 2) * s.height * 0.22
          + math.sin(t * 40 - time * 3) * s.height * 0.12;
      if (x == 0) { p.moveTo(x, y); } else { p.lineTo(x, y); }
    }
    cv.drawPath(p, Paint()..color = color..style = PaintingStyle.stroke
      ..strokeWidth = 3..strokeCap = StrokeCap.round);
  }

  void circle(Canvas cv, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final base = math.min(s.width, s.height) * 0.26;
    for (var i = 0; i < 48; i++) {
      final a = i / 48 * 6.283;
      final d = Offset(math.cos(a), math.sin(a));
      cv.drawLine(c + d * base, c + d * (base + base * lv(i, 48)),
        Paint()..color = color..strokeWidth = 3..strokeCap = StrokeCap.round);
    }
    cv.drawCircle(c, base * 0.55, Paint()..color = color);
  }

  void pulse(Canvas cv, Size s) {
    final c = Offset(s.width / 2, s.height / 2);
    final r = math.min(s.width, s.height) / 2;
    for (var i = 1; i <= 3; i++) {
      final t = (time / 6.283 + i / 3) % 1;
      cv.drawCircle(c, r * t, Paint()
        ..color = color.withValues(alpha: (1 - t) * 0.45)
        ..style = PaintingStyle.stroke..strokeWidth = 3);
    }
    cv.drawCircle(c, r * 0.3, Paint()..color = color);
  }

  void grid(Canvas cv, Size s) {
    const n = 24;
    const rows = 5;
    final dx = s.width / n;
    final dy = s.height / rows;
    for (var i = 0; i < n; i++) {
      final lit = (lv(i, n) * rows).ceil();
      for (var r = 0; r < rows; r++) {
        final y = s.height - r * dy - dy / 2;
        if (type == VisualizerType.dots) {
          cv.drawCircle(Offset(i * dx + dx / 2, y), math.min(dx, dy) * 0.28,
            Paint()..color = r < lit ? col(i * dx, s) : color.withValues(alpha: 0.12));
        } else if (r < lit) {
          cv.drawRRect(RRect.fromRectAndRadius(
            Rect.fromLTWH(i * dx + 2, y - dy / 2 + 2, dx - 4, dy - 4),
            const Radius.circular(3)), Paint()..color = col(i * dx, s));
        }
      }
    }
  }

  @override
  bool shouldRepaint(_P old) => true;
}
