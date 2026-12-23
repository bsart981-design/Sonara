import 'package:flutter/material.dart';

import 'player_theme_data.dart';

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
