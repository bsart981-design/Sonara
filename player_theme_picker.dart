import 'package:flutter/material.dart';

import 'player_theme_data.dart';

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
