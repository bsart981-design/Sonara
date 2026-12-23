import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'player_theme_data.dart';

class BlobPlayerTheme extends StatelessWidget {
  final PlayerThemeData d;
  const BlobPlayerTheme({super.key, required this.d});

  @override
  Widget build(BuildContext context) {
    final p = d.duration.inMilliseconds == 0
        ? 0.0
        : (d.position.inMilliseconds / d.duration.inMilliseconds)
            .clamp(0.0, 1.0);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                    color: Colors.redAccent, shape: BoxShape.circle),
                child: const Icon(Icons.music_note,
                    color: Colors.white, size: 18),
              ),
              const Spacer(),
              const Text('Favorite music',
                  style: TextStyle(
                      color: Colors.black87, fontWeight: FontWeight.w700)),
              const Spacer(),
              const Icon(Icons.menu, color: Colors.black54),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: 220,
            height: 220,
            child: CustomPaint(
              painter: _BlobPainter(color: Colors.pink.shade200),
              child: Center(
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.pink.shade100,
                  ),
                  child: const Icon(Icons.music_note,
                      size: 60, color: Colors.pink),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(d.song.title.toUpperCase(),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700)),
          Text(d.song.artist,
              style: const TextStyle(color: Colors.black54, fontSize: 13)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 60,
            child: CustomPaint(painter: _WavePainter(progress: p)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(fmtDuration(d.position),
                    style: const TextStyle(color: Colors.black54)),
                Text(fmtDuration(d.duration),
                    style: const TextStyle(color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: Icon(Icons.repeat,
                    color: d.loopLabel == 'off'
                        ? Colors.black26
                        : Colors.black),
                onPressed: d.onCycleRepeat,
              ),
              IconButton(
                  iconSize: 28,
                  icon: const Icon(Icons.skip_previous, color: Colors.black),
                  onPressed: d.onPrevious),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                decoration: const BoxDecoration(
                    color: Colors.redAccent, shape: BoxShape.circle),
                child: IconButton(
                  iconSize: 34,
                  icon: Icon(d.playing ? Icons.pause : Icons.play_arrow,
                      color: Colors.white),
                  onPressed: d.onTogglePlay,
                ),
              ),
              IconButton(
                  iconSize: 28,
                  icon: const Icon(Icons.skip_next, color: Colors.black),
                  onPressed: d.onNext),
              IconButton(
                icon: Icon(Icons.favorite,
                    color: d.isFav ? Colors.redAccent : Colors.black54),
                onPressed: d.onToggleFav,
              ),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  final Color color;
  _BlobPainter({required this.color});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2.4;
    for (int i = 0; i <= 360; i += 10) {
      final rad = i * math.pi / 180;
      final rr = r * (1 + 0.12 * math.sin(rad * 3));
      final x = c.dx + rr * math.cos(rad);
      final y = c.dy + rr * math.sin(rad);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WavePainter extends CustomPainter {
  final double progress;
  _WavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final t = x / size.width;
      final y = size.height / 2 +
          15 * math.sin(t * math.pi * 2) * (1 - t) -
          10 * (t < progress ? 1 : 0);
      x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(path, paint);
    final dotX = progress * size.width;
    final dotY = size.height / 2 +
        15 * math.sin(progress * math.pi * 2) * (1 - progress);
    canvas.drawCircle(
        Offset(dotX, dotY), 6, Paint()..color = Colors.redAccent);
  }

  @override
  bool shouldRepaint(covariant _WavePainter old) => old.progress != progress;
}
