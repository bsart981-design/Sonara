import 'dart:math' as math;

import 'package:flutter/material.dart';

enum VisualizerType {
  bars('Bars'),
  wave('Wave'),
  spectrum('Spectrum'),
  circle('Circle'),
  dots('Dots'),
  pulse('Pulse'),
  mirror('Mirror'),
  blocks('Blocks');

  final String label;
  const VisualizerType(this.label);
}

class AudioVisualizer extends StatefulWidget {
  final VisualizerType type;
  final Color color;
  final bool playing;
  final double progress;
  final double height;

  const AudioVisualizer({
    super.key,
    required this.type,
    required this.color,
    this.playing = true,
    this.progress = 1,
    this.height = 80,
  });

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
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
        builder: (context, _) => CustomPaint(
          painter: _VisualizerPainter(
            type: widget.type,
            color: widget.color,
            time: widget.playing ? _c.value * math.pi * 2 : 0.8,
            progress: widget.progress.clamp(0.0, 1.0),
          ),
        ),
      ),
    );
  }
}

class _VisualizerPainter extends CustomPainter {
  final VisualizerType type;
  final Color color;
  final double time;
  final double progress;

  const _VisualizerPainter({
    required this.type,
    required this.color,
    required this.time,
    required this.progress,
  });

  double _level(int i, int count) {
    final a = math.sin(time * 2 + i * 0.55).abs();
    final b = math.sin(time * 3.7 + i * 1.3).abs();
    final edge = 1 - ((i / count) - 0.5).abs() * 0.7;
    return (0.15 + 0.85 * ((a + b) / 2) * edge).clamp(0.08, 1.0);
  }

  Color _c(double x, Size size) =>
      color.withValues(alpha: x <= size.width * progress ? 1 : 0.25);

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case VisualizerType.bars:
        _bars(canvas, size, mirror: false);
      case VisualizerType.mirror:
        _bars(canvas, size, mirror: true);
      case VisualizerType.wave:
        _wave(canvas, size);
      case VisualizerType.spectrum:
        _spectrum(canvas, size);
      case VisualizerType.circle:
        _circle(canvas, size);
      case VisualizerType.dots:
        _dots(canvas, size);
      case VisualizerType.pulse:
        _pulse(canvas, size);
      case VisualizerType.blocks:
        _blocks(canvas, size);
    }
  }

  void _bars(Canvas canvas, Size size, {required bool mirror}) {
    const count = 32;
    final step = size.width / count;
    final w = step * 0.55;
    for (var i = 0; i < count; i++) {
      final h = size.height * _level(i, count) * (mirror ? 0.92 : 0.95);
      final x = i * step + (step - w) / 2;
      final top = mirror ? (size.height - h) / 2 : size.height - h;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, top, w, h),
          Radius.circular(w / 2),
        ),
        Paint()..color = _c(x, size),
      );
    }
  }

  void _wave(Canvas canvas, Size size) {
    final path = Path();
    for (var x = 0.0; x <= size.width; x += 3) {
      final t = x / size.width;
      final amp = size.height * 0.38 * (0.4 + 0.6 * math.sin(t * math.pi));
      final y = size.height / 2 +
          math.sin(t * math.pi * 6 + time * 2) * amp * 0.6 +
          math.sin(t * math.pi * 13 - time * 3) * amp * 0.4;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _spectrum(Canvas canvas, Size size) {
    const count = 24;
    final step = size.width / count;
    for (var i = 0; i < count; i++) {
      final h = size.height * _level(i, count);
      final x = i * step;
      final rect = Rect.fromLTWH(x + 1, size.height - h, step - 2, h);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [_c(x, size), _c(x, size).withValues(alpha: 0.3)],
          ).createShader(rect),
      );
    }
  }

  void _circle(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final base = math.min(size.width, size.height) * 0.26;
    const count = 48;
    for (var i = 0; i < count; i++) {
      final angle = i / count * math.pi * 2;
      final len = base * (0.35 + _level(i, count));
      final p1 = center + Offset(math.cos(angle), math.sin(angle)) * base;
      final p2 =
          center + Offset(math.cos(angle), math.sin(angle)) * (base + len);
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = color
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(center, base * 0.55, Paint()..color = color);
  }

  void _dots(Canvas canvas, Size size) {
    const cols = 24;
    const rows = 5;
    final dx = size.width / cols;
    final dy = size.height / rows;
    for (var i = 0; i < cols; i++) {
      final lit = (_level(i, cols) * rows).ceil();
      for (var r = 0; r < rows; r++) {
        final active = r < lit;
        canvas.drawCircle(
          Offset(i * dx + dx / 2, size.height - r * dy - dy / 2),
          math.min(dx, dy) * 0.28,
          Paint()
            ..color = active
                ? _c(i * dx, size)
                : color.withValues(alpha: 0.12),
        );
      }
    }
  }

  void _pulse(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = math.min(size.width, size.height) / 2;
    for (var i = 3; i >= 1; i--) {
      final t = ((
