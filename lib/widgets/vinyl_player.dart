import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

import 'album_art.dart';

/// Spinning vinyl record with a tonearm that lands when [playing] is true.
class VinylPlayer extends StatefulWidget {
  final int albumId;
  final bool playing;
  final double size;
  final Color accent;

  const VinylPlayer({
    super.key,
    required this.albumId,
    required this.playing,
    required this.size,
    required this.accent,
  });

  @override
  State<VinylPlayer> createState() => _VinylPlayerState();
}

class _VinylPlayerState extends State<VinylPlayer>
    with TickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  late final AnimationController _arm = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: widget.playing ? 1.0 : 0.0,
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(VinylPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playing != widget.playing) _sync();
  }

  void _sync() {
    if (widget.playing) {
      _arm.forward();
      _spin.repeat();
    } else {
      _arm.reverse();
      _spin.stop();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    _arm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final disc = s * 0.80;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        children: [
          Positioned(
            left: s * 0.03,
            top: s * 0.17,
            width: disc,
            height: disc,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RepaintBoundary(
                  child: RotationTransition(
                    turns: _spin,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: Size.square(disc),
                          painter: _GroovePainter(),
                        ),
                        AlbumArt(
                          id: widget.albumId,
                          type: ArtworkType.ALBUM,
                          size: disc * 0.44,
                          circle: true,
                          decodeSize: 500,
                        ),
                        Container(
                          width: disc * 0.05,
                          height: disc * 0.05,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF111111),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                IgnorePointer(
                  child: CustomPaint(
                    size: Size.square(disc),
                    painter: _GlossPainter(),
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _arm,
                builder: (context, _) => CustomPaint(
                  painter: _ArmPainter(
                    t: Curves.easeInOut.transform(_arm.value),
                    color: widget.accent,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroovePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF0B0B0B));
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = Colors.white.withValues(alpha: 0.07);
    for (double rr = r * 0.50; rr < r * 0.98; rr += r * 0.022) {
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

class _GlossPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shader = SweepGradient(
      colors: [
        Colors.transparent,
        Colors.white.withValues(alpha: 0.10),
        Colors.transparent,
        Colors.transparent,
        Colors.white.withValues(alpha: 0.08),
        Colors.transparent,
        Colors.transparent,
      ],
      stops: const [0.0, 0.08, 0.16, 0.5, 0.58, 0.66, 1.0],
    ).createShader(rect);
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2,
      Paint()..shader = shader,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ArmPainter extends CustomPainter {
  final double t;
  final Color color;

  _ArmPainter({required this.t, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final pivot = Offset(s * 0.88, s * 0.07);
    // Parked slightly outward when stopped, lands on the record when playing.
    final angle = -0.12 + 0.54 * t;
    final dir = Offset(-math.sin(angle), math.cos(angle));
    final end = pivot + dir * (s * 0.56);

    canvas.drawLine(
      pivot + const Offset(2, 3),
      end + const Offset(2, 3),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.35)
        ..strokeWidth = s * 0.022
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      pivot - dir * (s * 0.08),
      pivot,
      Paint()
        ..color = const Color(0xFF9A9A9A)
        ..strokeWidth = s * 0.03
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      pivot,
      end,
      Paint()
        ..color = const Color(0xFFCFCFCF)
        ..strokeWidth = s * 0.016
        ..strokeCap = StrokeCap.round,
    );

    canvas.save();
    canvas.translate(end.dx, end.dy);
    canvas.rotate(angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(0, s * 0.012),
          width: s * 0.045,
          height: s * 0.07,
        ),
        Radius.circular(s * 0.01),
      ),
      Paint()..color = color,
    );
    canvas.restore();

    canvas.drawCircle(pivot, s * 0.05, Paint()..color = const Color(0xFF2A2A2A));
    canvas.drawCircle(
      pivot,
      s * 0.05,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = color,
    );
    canvas.drawCircle(pivot, s * 0.02, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ArmPainter old) =>
      old.t != t || old.color != color;
}
