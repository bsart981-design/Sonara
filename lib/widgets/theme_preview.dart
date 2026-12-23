import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/player_style.dart';

/// Small drawing of a theme: its colors and its player layout.
class ThemePreview extends StatelessWidget {
  final SonaraPalette palette;

  const ThemePreview({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PreviewPainter(palette),
      size: Size.infinite,
    );
  }
}

class _PreviewPainter extends CustomPainter {
  final SonaraPalette p;

  _PreviewPainter(this.p);

  Paint _fill(Color c) => Paint()..color = c;

  Paint _stroke(Color c, double w) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..color = c;

  void _disc(Canvas canvas, Offset c, double r) {
    canvas.drawCircle(c, r, _fill(const Color(0xFF0B0B0B)));
    for (final f in [0.55, 0.72, 0.88]) {
      canvas.drawCircle(c, r * f, _stroke(Colors.white.withValues(alpha: 0.10), 1));
    }
    canvas.drawCircle(c, r * 0.32, _fill(p.primary));
  }

  void _arm(Canvas canvas, Offset from, Offset to, double w) {
    canvas.drawLine(from, to, _stroke(Colors.white70, w * 0.02));
    canvas.drawCircle(from, w * 0.04, _fill(p.primary));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.primary.withValues(alpha: 0.32), p.background],
        ).createShader(rect),
    );

    switch (p.style) {
      case PlayerStyle.vinyl:
        _disc(canvas, Offset(w * 0.44, h * 0.44), w * 0.30);
        _arm(canvas, Offset(w * 0.86, h * 0.10), Offset(w * 0.62, h * 0.46), w);
      case PlayerStyle.turntable:
        canvas.save();
        canvas.clipRect(rect);
        _disc(canvas, Offset(w * 0.30, h * 0.52), w * 0.52);
        canvas.restore();
        _arm(canvas, Offset(w * 0.86, h * 0.10), Offset(w * 0.55, h * 0.50), w);
      case PlayerStyle.arc:
        {
          final u = RRect.fromLTRBAndCorners(
            w * 0.24,
            h * 0.04,
            w * 0.76,
            h * 0.56,
            topLeft: Radius.circular(w * 0.05),
            topRight: Radius.circular(w * 0.05),
            bottomLeft: Radius.circular(w * 0.26),
            bottomRight: Radius.circular(w * 0.26),
          );
          canvas.drawRRect(u, _fill(p.surface));
          canvas.drawCircle(Offset(w * 0.5, h * 0.31), w * 0.15, _fill(p.primary));
          final arc = Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.56),
            width: w * 0.78,
            height: h * 0.44,
          );
          canvas.drawArc(
            arc,
            0,
            math.pi,
            false,
            _stroke(p.text.withValues(alpha: 0.45), 2),
          );
        }
      case PlayerStyle.wave:
        {
          canvas.drawCircle(
            Offset(w * 0.62, h * 0.30),
            w * 0.20,
            _fill(const Color(0xFF0B0B0B)),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(w * 0.16, h * 0.10, w * 0.42, w * 0.42),
              Radius.circular(w * 0.05),
            ),
            _fill(p.primary.withValues(alpha: 0.85)),
          );
          final path = Path()..moveTo(w * 0.12, h * 0.72);
          for (var i = 1; i <= 30; i++) {
            final u = i / 30;
            path.lineTo(
              w * 0.12 + u * w * 0.76,
              h * 0.72 + math.sin(u * 2 * math.pi * 1.25 + 0.6) * h * 0.05,
            );
          }
          canvas.drawPath(path, _stroke(p.text.withValues(alpha: 0.5), 2));
        }
      case PlayerStyle.oval:
        {
          final center = Offset(w * 0.5, h * 0.36);
          canvas.drawOval(
            Rect.fromCenter(center: center, width: w * 0.40, height: h * 0.50),
            _fill(p.primary.withValues(alpha: 0.85)),
          );
          canvas.drawArc(
            Rect.fromCenter(center: center, width: w * 0.56, height: h * 0.66),
            0,
            math.pi,
            false,
            _stroke(p.text.withValues(alpha: 0.5), 2),
          );
        }
      case PlayerStyle.dial:
        {
          final c = Offset(w * 0.5, h * 0.40);
          final r = w * 0.34;
          for (var i = 0; i < 36; i++) {
            final a = i * 2 * math.pi / 36;
            canvas.drawLine(
              c + Offset(math.cos(a) * r * 0.82, math.sin(a) * r * 0.82),
              c + Offset(math.cos(a) * r * 0.95, math.sin(a) * r * 0.95),
              _stroke(p.text.withValues(alpha: 0.35), 1.5),
            );
          }
          canvas.drawArc(
            Rect.fromCircle(center: c, radius: r),
            -math.pi / 2,
            math.pi * 1.2,
            false,
            _stroke(p.text, 4),
          );
          canvas.drawCircle(c, r * 0.55, _fill(p.primary.withValues(alpha: 0.85)));
        }
    }

    final y = h * 0.90;
    final dot = _fill(p.text.withValues(alpha: 0.5));
    canvas.drawCircle(Offset(w * 0.34, y), w * 0.03, dot);
    canvas.drawCircle(Offset(w * 0.66, y), w * 0.03, dot);
    canvas.drawCircle(Offset(w * 0.5, y), w * 0.05, _fill(p.primary));
  }

  @override
  bool shouldRepaint(covariant _PreviewPainter old) => old.p != p;
}
