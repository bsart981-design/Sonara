import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated bars that move while music plays. This is a visual effect tied to
/// the play/pause state, not a real spectrum analysis of the audio.
class AudioVisualizer extends StatefulWidget {
  final bool playing;
  final Color color;
  final double height;

  const AudioVisualizer({
    super.key,
    required this.playing,
    required this.color,
    this.height = 48,
  });

  @override
  State<AudioVisualizer> createState() => _AudioVisualizerState();
}

class _AudioVisualizerState extends State<AudioVisualizer>
    with TickerProviderStateMixin {
  late final AnimationController _phase = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );
  late final AnimationController _amp = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
    value: widget.playing ? 1.0 : 0.0,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(AudioVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playing != widget.playing) _sync();
  }

  void _sync() {
    if (widget.playing) {
      _phase.repeat();
      _amp.forward();
    } else {
      _amp.reverse().whenComplete(() {
        if (mounted && !widget.playing) _phase.stop();
      });
    }
  }

  @override
  void dispose() {
    _phase.dispose();
    _amp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: Listenable.merge([_phase, _amp]),
        builder: (context, _) => CustomPaint(
          painter: _BarsPainter(
            phase: _phase.value,
            amp: _amp.value,
            color: widget.color,
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  final double phase;
  final double amp;
  final Color color;

  _BarsPainter({required this.phase, required this.amp, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    const bars = 32;
    const gap = 4.0;
    final w = (size.width - gap * (bars - 1)) / bars;
    final paint = Paint();
    for (var i = 0; i < bars; i++) {
      final a = math.sin(phase * 2 * math.pi * 2 + i * 0.55);
      final b = math.sin(phase * 2 * math.pi * 3 + i * 1.15);
      final v = (a + b) / 4 + 0.5;
      final h = math.max(4.0, (0.15 + 0.85 * v) * amp * size.height);
      final x = i * (w + gap);
      paint.color = color.withValues(alpha: 0.45 + 0.55 * v);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, (size.height - h) / 2, w, h),
          Radius.circular(w / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) =>
      old.phase != phase || old.amp != amp || old.color != color;
}
