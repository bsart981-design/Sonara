import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Circular dial with tick marks. The ring shows progress; drag it to seek.
/// [center] is built once (it does not rebuild on every tick), and
/// [labelBuilder] draws the live time label.
class DialSeek extends StatefulWidget {
  final Stream<Duration> positionStream;
  final Duration total;
  final ValueChanged<Duration> onSeek;
  final double size;
  final Color tickColor;
  final Color progressColor;
  final Widget center;
  final Widget Function(Duration position) labelBuilder;

  const DialSeek({
    super.key,
    required this.positionStream,
    required this.total,
    required this.onSeek,
    required this.size,
    required this.tickColor,
    required this.progressColor,
    required this.center,
    required this.labelBuilder,
  });

  @override
  State<DialSeek> createState() => _DialSeekState();
}

class _DialSeekState extends State<DialSeek> {
  double? _drag;

  double? _tFromTouch(Offset p) {
    final c = widget.size / 2;
    final dx = p.dx - c;
    final dy = p.dy - c;
    // Ignore touches in the middle so inner buttons do not seek.
    if (math.sqrt(dx * dx + dy * dy) < c * 0.62) return null;
    var theta = math.atan2(dx, -dy);
    if (theta < 0) theta += 2 * math.pi;
    final t = theta / (2 * math.pi);
    final last = _drag;
    if (last != null && (t - last).abs() > 0.5) return last;
    return t;
  }

  void _update(Offset p) {
    final t = _tFromTouch(p);
    if (t != null) setState(() => _drag = t);
  }

  void _finish() {
    final t = _drag;
    final ms = widget.total.inMilliseconds;
    if (t != null && ms > 0) {
      widget.onSeek(Duration(milliseconds: (t * ms).round()));
    }
    setState(() => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = widget.total.inMilliseconds;
    return StreamBuilder<Duration>(
      stream: widget.positionStream,
      builder: (context, snap) {
        final posMs = (snap.data ?? Duration.zero).inMilliseconds;
        final live =
            totalMs > 0 ? (posMs / totalMs).clamp(0.0, 1.0).toDouble() : 0.0;
        final t = _drag ?? live;
        final shown = Duration(milliseconds: (t * totalMs).round());
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => _update(d.localPosition),
                  onPanUpdate: (d) => _update(d.localPosition),
                  onPanEnd: (_) => _finish(),
                  onTapUp: (d) {
                    _update(d.localPosition);
                    _finish();
                  },
                  child: CustomPaint(
                    painter: _DialPainter(
                      t: t,
                      tickColor: widget.tickColor,
                      progressColor: widget.progressColor,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: const Alignment(0, -0.12),
                child: widget.center,
              ),
              Align(
                alignment: const Alignment(0, 0.52),
                child: IgnorePointer(child: widget.labelBuilder(shown)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DialPainter extends CustomPainter {
  final double t;
  final Color tickColor;
  final Color progressColor;

  _DialPainter({
    required this.t,
    required this.tickColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    const n = 72;
    final tick = Paint()
      ..color = tickColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / n;
      final isLong = i % 6 == 0;
      final r1 = r * 0.80;
      final r2 = r * (isLong ? 0.91 : 0.86);
      canvas.drawLine(
        c + Offset(math.cos(a) * r1, math.sin(a) * r1),
        c + Offset(math.cos(a) * r2, math.sin(a) * r2),
        tick,
      );
    }

    final ring = Rect.fromCircle(center: c, radius: r * 0.955);
    canvas.drawArc(
      ring,
      0,
      2 * math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = progressColor.withValues(alpha: 0.18),
    );
    canvas.drawArc(
      ring,
      -math.pi / 2,
      2 * math.pi * t,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round
        ..color = progressColor,
    );
    final ang = -math.pi / 2 + 2 * math.pi * t;
    final thumb =
        c + Offset(math.cos(ang) * r * 0.955, math.sin(ang) * r * 0.955);
    canvas.drawCircle(thumb, 9, Paint()..color = progressColor);
  }

  @override
  bool shouldRepaint(covariant _DialPainter old) =>
      old.t != t ||
      old.tickColor != tickColor ||
      old.progressColor != progressColor;
}
