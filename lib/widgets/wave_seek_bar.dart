import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Wavy seek line with a dot. Drag or tap to seek.
class WaveSeekBar extends StatefulWidget {
  final Stream<Duration> positionStream;
  final Duration total;
  final ValueChanged<Duration> onSeek;
  final double height;
  final Color activeColor;
  final Color trackColor;

  const WaveSeekBar({
    super.key,
    required this.positionStream,
    required this.total,
    required this.onSeek,
    required this.activeColor,
    required this.trackColor,
    this.height = 80,
  });

  @override
  State<WaveSeekBar> createState() => _WaveSeekBarState();
}

class _WaveSeekBarState extends State<WaveSeekBar> {
  static const double _pad = 12;
  double? _drag;

  double _tFromX(double dx, double w) =>
      ((dx - _pad) / (w - 2 * _pad)).clamp(0.0, 1.0).toDouble();

  void _seekTo(double t) {
    final ms = widget.total.inMilliseconds;
    if (ms > 0) widget.onSeek(Duration(milliseconds: (t * ms).round()));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        return StreamBuilder<Duration>(
          stream: widget.positionStream,
          builder: (context, snap) {
            final totalMs = widget.total.inMilliseconds;
            final posMs = (snap.data ?? Duration.zero).inMilliseconds;
            final live = totalMs > 0
                ? (posMs / totalMs).clamp(0.0, 1.0).toDouble()
                : 0.0;
            final t = _drag ?? live;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onHorizontalDragStart: (d) =>
                  setState(() => _drag = _tFromX(d.localPosition.dx, w)),
              onHorizontalDragUpdate: (d) =>
                  setState(() => _drag = _tFromX(d.localPosition.dx, w)),
              onHorizontalDragEnd: (_) {
                final end = _drag;
                if (end != null) _seekTo(end);
                setState(() => _drag = null);
              },
              onTapUp: (d) => _seekTo(_tFromX(d.localPosition.dx, w)),
              child: SizedBox(
                width: w,
                height: widget.height,
                child: CustomPaint(
                  painter: _WavePainter(
                    t: t,
                    active: widget.activeColor,
                    track: widget.trackColor,
                    pad: _pad,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _WavePainter extends CustomPainter {
  final double t;
  final Color active;
  final Color track;
  final double pad;

  _WavePainter({
    required this.t,
    required this.active,
    required this.track,
    required this.pad,
  });

  double _y(double u, double h) =>
      h / 2 + math.sin(u * 2 * math.pi * 1.25 + 0.6) * h * 0.28;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const steps = 90;
    final path = Path();
    for (var i = 0; i <= steps; i++) {
      final u = i / steps;
      final x = pad + u * (w - 2 * pad);
      final y = _y(u, h);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = track;
    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = active;

    canvas.drawPath(path, trackPaint);
    final tx = pad + t * (w - 2 * pad);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, tx, h));
    canvas.drawPath(path, activePaint);
    canvas.restore();
    canvas.drawCircle(Offset(tx, _y(t, h)), 8, Paint()..color = active);
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) =>
      old.t != t || old.active != active || old.track != track;
}
