import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'player_theme_data.dart';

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
