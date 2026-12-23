import 'package:flutter/material.dart';

import 'player_theme_data.dart';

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
