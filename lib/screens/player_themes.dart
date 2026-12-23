import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/song.dart';

// ─── Metadata ───
class PlayerThemeInfo {
  final int index;
  final String nameAr;
  final String nameEn;
  final String subtitleAr;
  final String subtitleEn;
  final IconData icon;

  const PlayerThemeInfo({
    required this.index,
    required this.nameAr,
    required this.nameEn,
    required this.subtitleAr,
    required this.subtitleEn,
    required this.icon,
  });
}

const List<PlayerThemeInfo> kPlayerThemes = [
  PlayerThemeInfo(
    index: 0,
    nameAr: 'فينيل كلاسيكي',
    nameEn: 'Vinyl Classic',
    subtitleAr: 'قرص دوّار ذهبي',
    subtitleEn: 'Spinning gold disc',
    icon: Icons.album,
  ),
  PlayerThemeInfo(
    index: 1,
    nameAr: 'بوستر سينمائي',
    nameEn: 'Poster Card',
    subtitleAr: 'غلاف كبير وقوس تقدم',
    subtitleEn: 'Big cover & progress arc',
    icon: Icons.image,
  ),
  PlayerThemeInfo(
    index: 2,
    nameAr: 'موجة ناعمة',
    nameEn: 'Soft Blob',
    subtitleAr: 'دائرة وموجة انسيابية',
    subtitleEn: 'Blob & wave progress',
    icon: Icons.blur_on,
  ),
  PlayerThemeInfo(
    index: 3,
    nameAr: 'كاسيت',
    nameEn: 'Cassette',
    subtitleAr: 'شريط كلاسيكي وذراع',
    subtitleEn: 'Classic tape & tonearm',
    icon: Icons.radio,
  ),
  PlayerThemeInfo(
    index: 4,
    nameAr: 'زجاج مضيء',
    nameEn: 'Glass Frame',
    subtitleAr: 'لوحة زجاجية زرقاء',
    subtitleEn: 'Frosted blue glass panel',
    icon: Icons.layers,
  ),
  PlayerThemeInfo(
    index: 5,
    nameAr: 'بطاقات مكدسة',
    nameEn: 'Stacked Cards',
    subtitleAr: 'بطاقات متراكبة',
    subtitleEn: 'Layered card deck',
    icon: Icons.view_carousel,
  ),
];

// ─── Shared data passed to every theme ───
class PlayerThemeData {
  final Song song;
  final bool playing;
  final Duration position;
  final Duration duration;
  final bool isFav;
  final bool shuffle;
  final String loopLabel;
  final Color accent;
  final Color background;
  final VoidCallback onTogglePlay;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onToggleFav;
  final VoidCallback onCycleRepeat;
  final VoidCallback onToggleShuffle;
  final ValueChanged<Duration> onSeek;

  PlayerThemeData({
    required this.song,
    required this.playing,
    required this.position,
    required this.duration,
    required this.isFav,
    required this.shuffle,
    required this.loopLabel,
    required this.accent,
    required this.background,
    required this.onTogglePlay,
    required this.onNext,
    required this.onPrevious,
    required this.onToggleFav,
    required this.onCycleRepeat,
    required this.onToggleShuffle,
    required this.onSeek,
  });
}

String fmtDuration(Duration d) =>
    '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';

// ═════════════════════════════════════════════
// 1) POSTER THEME
// ═════════════════════════════════════════════
class PosterPlayerTheme extends StatelessWidget {
  final PlayerThemeData d;
  const PosterPlayerTheme({super.key, required this.d});

  @override
  Widget build(BuildContext context) {
    final progress = d.duration.inMilliseconds == 0
        ? 0.0
        : (d.position.inMilliseconds / d.duration.inMilliseconds)
            .clamp(0.0, 1.0);
    return Container(
      color: const Color(0xFFE5E5E5),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.black54),
            ),
            child: const Text('Created for you',
                style: TextStyle(fontSize: 10, color: Colors.black54)),
          ),
          const SizedBox(height: 20),
          Text(
            d.song.title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.black,
                fontSize: 22,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(d.song.artist,
              style: const TextStyle(color: Colors.black54, fontSize: 14)),
          const SizedBox(height: 24),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.grey.shade800,
                      ),
                      child: const Icon(Icons.music_note,
                          size: 90, color: Colors.white24),
                    ),
                    SizedBox(
                      width: 230,
                      height: 230,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 2.5,
                        backgroundColor: Colors.black12,
                        valueColor:
                            const AlwaysStoppedAnimation(Colors.black87),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Text(fmtDuration(d.position),
              style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(Icons.repeat,
                    color: d.loopLabel == 'off'
                        ? Colors.black26
                        : Colors.black),
                onPressed: d.onCycleRepeat,
              ),
              IconButton(
                  iconSize: 30,
                  icon: const Icon(Icons.skip_previous, color: Colors.black),
                  onPressed: d.onPrevious),
              Container(
                decoration: const BoxDecoration(
                    color: Colors.black, shape: BoxShape.circle),
                child: IconButton(
                  iconSize: 34,
                  icon: Icon(d.playing ? Icons.pause : Icons.play_arrow,
                      color: Colors.white),
                  onPressed: d.onTogglePlay,
                ),
              ),
              IconButton(
                  iconSize: 30,
                  icon: const Icon(Icons.skip_next, color: Colors.black),
                  onPressed: d.onNext),
              IconButton(
                icon: Icon(Icons.shuffle,
                    color: d.shuffle ? Colors.black : Colors.black26),
                onPressed: d.onToggleShuffle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════
// 2) BLOB THEME
// ═════════════════════════════════════════════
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

// ═════════════════════════════════════════════
// 3) CASSETTE THEME
// ═════════════════════════════════════════════
class CassettePlayerTheme extends StatefulWidget {
  final PlayerThemeData d;
  const CassettePlayerTheme({super.key, required this.d});

  @override
  State<CassettePlayerTheme> createState() => _CassettePlayerThemeState();
}

class _CassettePlayerThemeState extends State<CassettePlayerTheme>
    with SingleTickerProviderStateMixin {
  late AnimationController _rot;

  @override
  void initState() {
    super.initState();
    _rot = AnimationController(
        vsync: this, duration: const Duration(seconds: 6));
    if (widget.d.playing) _rot.repeat();
  }

  @override
  void didUpdateWidget(covariant CassettePlayerTheme old) {
    super.didUpdateWidget(old);
    if (old.d.playing != widget.d.playing) {
      widget.d.playing ? _rot.repeat() : _rot.stop();
    }
  }

  @override
  void dispose() {
    _rot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.brown.shade900, Colors.brown.shade800, Colors.black],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Spacer(),
          SizedBox(
            height: 300,
            child: Stack(
              alignment: Alignment.center,
              children: [
                RotationTransition(
                  turns: _rot,
                  child: Container(
                    width: 270,
                    height: 270,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        Colors.black,
                        Colors.grey.shade900,
                        Colors.black,
                      ]),
                    ),
                    child: Center(
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.amber.shade200,
                          border: Border.all(
                              color: Colors.amber.shade700, width: 3),
                        ),
                        child: const Icon(Icons.album,
                            color: Colors.black54, size: 30),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  right: 20,
                  child: Transform.rotate(
                    angle: math.pi / 6,
                    child: Container(
                      width: 8,
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(d.song.artist,
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                iconSize: 32,
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                onPressed: d.onPrevious,
              ),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                child: IconButton(
                  icon: Icon(
                    d.playing ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 32,
                  ),
                  onPressed: d.onTogglePlay,
                ),
              ),
              IconButton(
                iconSize: 32,
                icon: const Icon(Icons.skip_next, color: Colors.white),
                onPressed: d.onNext,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════
// 4) GLASS THEME
// ═════════════════════════════════════════════
class GlassPlayerTheme extends StatelessWidget {
  final PlayerThemeData d;
  const GlassPlayerTheme({super.key, required this.d});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6), Color(0xFF60A5FA)],
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.arrow_back_ios, color: Colors.white70, size: 16),
              SizedBox(width: 8),
              Text('Playlist - My Favourite',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              Spacer(),
              Icon(Icons.menu, color: Colors.white70),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: 260,
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.35),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.2),
                        blurRadius: 30,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade300,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(Icons.album,
                      color: Colors.white, size: 40),
                ),
              ],
            ),
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.blue.shade700.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white30, width: 1),
                ),
                child: Column(
                  children: [
                    Text(d.song.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                    Text(d.song.artist,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 13)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white24,
                          child: Icon(Icons.album,
                              size: 14, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(d.song.album,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: Icon(Icons.repeat,
                              color: d.loopLabel == 'off'
                                  ? Colors.white38
                                  : Colors.white),
                          onPressed: d.onCycleRepeat,
                        ),
                        IconButton(
                          iconSize: 32,
                          icon: const Icon(Icons.skip_previous,
                              color: Colors.white),
                          onPressed: d.onPrevious,
                        ),
                        Container(
                          width: 55,
                          height: 55,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border:
                                Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                      Colors.black.withValues(alpha: 0.26),
                                  blurRadius: 10),
                            ],
                          ),
                          child: IconButton(
                            icon: Icon(
                                d.playing ? Icons.pause : Icons.play_arrow,
                                color: Colors.blue.shade700),
                            onPressed: d.onTogglePlay,
                          ),
                        ),
                        IconButton(
                          iconSize: 32,
                          icon: const Icon(Icons.skip_next,
                              color: Colors.white),
                          onPressed: d.onNext,
                        ),
                        IconButton(
                          icon: Icon(
                            d.isFav ? Icons.favorite : Icons.favorite_border,
                            color: d.isFav ? Colors.redAccent : Colors.white70,
                          ),
                          onPressed: d.onToggleFav,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════
// 5) STACKED CARDS THEME
// ═════════════════════════════════════════════
class StackedPlayerTheme extends StatelessWidget {
  final PlayerThemeData d;
  const StackedPlayerTheme({super.key, required this.d});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F172A), Color(0xFF1E293B), Color(0xFF0F172A)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: const Offset(-85, 10),
                  child: Transform.rotate(
                    angle: -0.18,
                    child: _sideCard(),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(85, 10),
                  child: Transform.rotate(
                    angle: 0.18,
                    child: _sideCard(),
                  ),
                ),
                _mainCard(),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.deepPurple.shade700,
                  ),
                  child: const Icon(Icons.album,
                      color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600)),
                      Text(d.song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 10)),
                    ],
                  ),
                ),
                const Icon(Icons.graphic_eq,
                    color: Colors.white54, size: 18),
                const SizedBox(width: 8),
                Text(
                  '${fmtDuration(d.position)} / ${fmtDuration(d.duration)}',
                  style:
                      const TextStyle(color: Colors.white60, fontSize: 11),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(Icons.shuffle,
                    color: d.shuffle ? Colors.white : Colors.white54),
                onPressed: d.onToggleShuffle,
              ),
              IconButton(
                iconSize: 28,
                icon: const Icon(Icons.skip_previous, color: Colors.white),
                onPressed: d.onPrevious,
              ),
              Container(
                decoration: const BoxDecoration(
                    color: Colors.white12, shape: BoxShape.circle),
                child: IconButton(
                  iconSize: 34,
                  icon: Icon(d.playing ? Icons.pause : Icons.play_arrow,
                      color: Colors.white),
                  onPressed: d.onTogglePlay,
                ),
              ),
              IconButton(
                iconSize: 28,
                icon: const Icon(Icons.skip_next, color: Colors.white),
                onPressed: d.onNext,
              ),
              IconButton(
                icon: Icon(Icons.repeat,
                    color: d.loopLabel == 'off'
                        ? Colors.white54
                        : Colors.white),
                onPressed: d.onCycleRepeat,
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _sideCard() {
    return Opacity(
      opacity: 0.5,
      child: Container(
        width: 170,
        height: 250,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.blue.shade900, Colors.black],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle, color: Colors.white12),
              ),
              const Spacer(),
              Text(d.song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 10)),
              Text(d.song.artist,
                  style:
                      const TextStyle(color: Colors.white54, fontSize: 9)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _mainCard() {
    return Container(
      width: 220,
      height: 320,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.grey.shade900,
        border: Border.all(color: Colors.white24, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.6),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: Container(
                color: Colors.black,
                child: const Center(
                  child: Icon(Icons.album,
                      size: 80, color: Colors.blueAccent),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(d.song.artist,
                    style:
                        const TextStyle(color: Colors.white54, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════
// THEME PICKER — Stacked Cards style
// ═════════════════════════════════════════════
class PlayerThemePicker extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;

  const PlayerThemePicker({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  State<PlayerThemePicker> createState() => _PlayerThemePickerState();
}

class _PlayerThemePickerState extends State<PlayerThemePicker> {
  late PageController _controller;
  late int _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.currentIndex;
    _controller = PageController(
      initialPage: _selected,
      viewportFraction: 0.62,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 340,
      child: PageView.builder(
        controller: _controller,
        itemCount: kPlayerThemes.length,
        onPageChanged: (i) {
          setState(() => _selected = i);
          widget.onChanged(i);
        },
        itemBuilder: (context, i) {
          final t = kPlayerThemes[i];
          final active = i == _selected;
          return AnimatedScale(
            duration: const Duration(milliseconds: 250),
            scale: active ? 1.0 : 0.88,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 250),
              opacity: active ? 1.0 : 0.5,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _ThemePreviewCard(
                  info: t,
                  active: active,
                  accent: scheme.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ThemePreviewCard extends StatelessWidget {
  final PlayerThemeInfo info;
  final bool active;
  final Color accent;

  const _ThemePreviewCard({
    required this.info,
    required this.active,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: Colors.black,
        border: Border.all(
          color: active ? accent : Colors.white24,
          width: active ? 2 : 1,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.3),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(23)),
              child: _buildPreview(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(info.icon, size: 18, color: accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        info.nameAr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  info.subtitleAr,
                  style: const TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    switch (info.index) {
      case 1:
        return Container(
          color: const Color(0xFFE5E5E5),
          child: Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade800,
              ),
              child: const Icon(Icons.music_note,
                  color: Colors.white30, size: 34),
            ),
          ),
        );
      case 2:
        return Container(
          color: Colors.white,
          child: Center(
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.pink.shade100,
              ),
              child: const Icon(Icons.music_note,
                  color: Colors.pink, size: 36),
            ),
          ),
        );
      case 3:
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.brown.shade800, Colors.black],
            ),
          ),
          child: Center(
            child: Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
              ),
              child: Center(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.amber.shade200,
                  ),
                ),
              ),
            ),
          ),
        );
      case 4:
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF60A5FA)],
            ),
          ),
          child: Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.4),
                border: Border.all(color: Colors.white54, width: 2),
              ),
              child: const Icon(Icons.album, color: Colors.white, size: 34),
            ),
          ),
        );
      case 5:
        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
            ),
          ),
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: const Offset(-20, 0),
                  child: Transform.rotate(
                    angle: -0.2,
                    child: Container(
                      width: 60,
                      height: 90,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(20, 0),
                  child: Transform.rotate(
                    angle: 0.2,
                    child: Container(
                      width: 60,
                      height: 90,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 70,
                  height: 110,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.shade900,
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Center(
                    child: Icon(Icons.album,
                        color: Colors.blueAccent, size: 34),
                  ),
                ),
              ],
            ),
          ),
        );
      default:
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(colors: [
              Colors.black,
              Colors.grey.shade900,
              Colors.black,
            ]),
          ),
          child: Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black,
                border: Border.all(color: Colors.white12, width: 2),
              ),
              child: Center(
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.amber.shade200,
                  ),
                ),
              ),
            ),
          ),
        );
    }
  }
}
