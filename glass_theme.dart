import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'player_theme_data.dart';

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
