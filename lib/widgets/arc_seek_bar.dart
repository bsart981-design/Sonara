import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Half-ellipse seek bar (curves downward). Drag or tap to seek.
class ArcSeekBar extends StatefulWidget {
  final Stream<Duration> positionStream;
  final Duration total;
  final ValueChanged<Duration> onSeek;
  final double height;
  final Color activeColor;
  final Color trackColor;

  const ArcSeekBar({
    super.key,
    required this.positionStream,
    required this.total,
    required this.onSeek,
    required this.activeColor,
    required this.trackColor,
    this.height = 90,
  });

  @override
  State<ArcSeekBar> createState() => _ArcSeekBarState();
}

class _ArcSeekBarState extends State<ArcSeekBar> {
  static const double _pad = 14;
  double? _drag;

  double _tFromTouch(Offset p, double w) {
    final cx = w / 2;
    final rx = w / 2 - _pad;
    final ry = widget.height - _pad;
    final dx = (p.dx - cx) / rx;
    var dy = p.dy / ry;
    if (dy < 0) dy = 0;
    final phi = math.atan2(dy, dx);
    return (1 - phi / math.pi).clamp(0.0, 1.0).toDouble();
  }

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
              onPanStart: (d) =>
                  setState(() => _drag = _tFromTouch(d.localPosition, w)),
              onPanUpdate: (d) =>
                  setState(() => _drag = _tFromTouch(d.localPosition, w)),
              onPanEnd: (_) {
                final end = _drag;
                if (end != null) _seekTo(end);
                setState(() => _drag = null);
              },
              onTapUp: (d) => _seekTo(_tFromTouch(d.localPosition, w)),
              child: SizedBox(
                width: w,
                height: widget.height,
                child: CustomPaint(
                  painter: _ArcPainter(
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

class _ArcPainter extends CustomPainter {
  final double t;
  final Color active;
  final Color track;
  final double pad;

  _ArcPainter({
    required this.t,
    required this.active,
    required this.track,
    required this.pad,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final rx = size.width / 2 - pad;
    final ry = size.height - pad;
    final rect = Rect.fromCenter(
      center: Offset(cx, 0),
      width: 2 * rx,
      height: 2 * ry,
    );

    canvas.drawArc(
      rect,
      0,
      math.pi,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = track,
    );
    canvas.drawArc(
      rect,
      math.pi,
      -math.pi * t,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = active,
    );

    final phi = math.pi * (1 - t);
    final thumb = Offset(cx + rx * math.cos(phi), ry * math.sin(phi));
    canvas.drawCircle(thumb, 10, Paint()..color = Colors.white);
    canvas.drawCircle(
      thumb,
      10,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = active,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcPainter old) =>
      old.t != t || old.active != active || old.track != track;
}
