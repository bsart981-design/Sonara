import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A grooved record that spins while [spinning] is true. The sheen and the
/// small marker rotate with it, so the spin is clearly visible.
class VinylDisc extends StatefulWidget {
  final double size;
  final bool spinning;
  final Widget? label;
  final Color? centerColor;

  const VinylDisc({
    super.key,
    required this.size,
    this.spinning = false,
    this.label,
    this.centerColor,
  });

  @override
  State<VinylDisc> createState() => _VinylDiscState();
}

class _VinylDiscState extends State<VinylDisc>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void initState() {
    super.initState();
    if (widget.spinning) _c.repeat();
  }

  @override
  void didUpdateWidget(VinylDisc oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.spinning != widget.spinning) {
      if (widget.spinning) {
        _c.repeat();
      } else {
        _c.stop();
      }
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return RepaintBoundary(
      child: RotationTransition(
        turns: _c,
        child: SizedBox(
          width: s,
          height: s,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: Size.square(s), painter: _DiscPainter()),
              if (widget.centerColor != null)
                Container(
                  width: s * 0.3,
                  height: s * 0.3,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.centerColor,
                  ),
                ),
              if (widget.label != null) widget.label!,
              Container(
                width: s * 0.04,
                height: s * 0.04,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF111111),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF0B0B0B));

    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = Colors.white.withValues(alpha: 0.07);
    for (double rr = r * 0.34; rr < r * 0.98; rr += r * 0.03) {
      canvas.drawCircle(c, rr, groove);
    }

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = SweepGradient(
          colors: [
            Colors.transparent,
            Colors.white.withValues(alpha: 0.16),
            Colors.transparent,
            Colors.transparent,
            Colors.white.withValues(alpha: 0.10),
            Colors.transparent,
            Colors.transparent,
          ],
          stops: const [0.0, 0.06, 0.14, 0.5, 0.56, 0.64, 1.0],
        ).createShader(rect),
    );

    canvas.drawCircle(
      c + Offset(math.cos(0.5) * r * 0.9, math.sin(0.5) * r * 0.9),
      r * 0.018,
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );

    canvas.drawCircle(
      c,
      r * 0.99,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
