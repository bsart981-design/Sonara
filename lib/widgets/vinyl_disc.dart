import 'package:flutter/material.dart';

/// A grooved black record that spins while [spinning] is true.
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
    duration: const Duration(seconds: 7),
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
