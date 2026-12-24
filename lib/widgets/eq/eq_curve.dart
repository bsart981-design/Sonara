import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/studio_theme.dart';

/// Frequency response curve drawn from the real band gains.
class EqCurve extends StatelessWidget {
  final List<double> hz;
  final List<double> gains;
  final double minDb;
  final double maxDb;
  final bool active;

  const EqCurve({
    super.key,
    required this.hz,
    required this.gains,
    required this.minDb,
    required this.maxDb,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _CurvePainter(
        hz: hz,
        gains: gains,
        minDb: minDb,
        maxDb: maxDb,
        active: active,
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  final List<double> hz;
  final List<double> gains;
  final double minDb;
  final double maxDb;
  final bool active;

  _CurvePainter({
    required this.hz,
    required this.gains,
    required this.minDb,
    required this.maxDb,
    required this.active,
  });

  static const double _pad = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final range = (maxDb - minDb) == 0 ? 1.0 : (maxDb - minDb);

    double xFor(double f) {
      final t = (math.log(f) - math.log(20)) /
          (math.log(20000) - math.log(20));
      return _pad + t.clamp(0.0, 1.0).toDouble() * (w - 2 * _pad);
    }

    double yFor(double g) =>
        _pad + (1 - (g - minDb) / range).clamp(0.0, 1.0).toDouble() *
            (h - 2 * _pad);

    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;
    for (final f in [100.0, 1000.0, 10000.0]) {
      canvas.drawLine(Offset(xFor(f), _pad), Offset(xFor(f), h - _pad), grid);
    }
    canvas.drawLine(Offset(_pad, yFor(maxDb)), Offset(w - _pad, yFor(maxDb)), grid);
    canvas.drawLine(Offset(_pad, yFor(minDb)), Offset(w - _pad, yFor(minDb)), grid);
    canvas.drawLine(
      Offset(_pad, yFor(0)),
      Offset(w - _pad, yFor(0)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..strokeWidth = 1,
    );

    if (hz.length < 2 || hz.length != gains.length) return;

    final color = active ? kStudioGold : Colors.white38;
    final pts = <Offset>[
      for (var i = 0; i < hz.length; i++) Offset(xFor(hz[i]), yFor(gains[i])),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1];
      final b = pts[i];
      final cx = (a.dx + b.dx) / 2;
      path.cubicTo(cx, a.dy, cx, b.dy, b.dx, b.dy);
    }

    final fill = Path.from(path)
      ..lineTo(pts.last.dx, h - _pad)
      ..lineTo(pts.first.dx, h - _pad)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.30),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );

    if (active) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = color.withValues(alpha: 0.35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
    for (final p in pts) {
      canvas.drawCircle(p, 3.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter old) => true;
}
