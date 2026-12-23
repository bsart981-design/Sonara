import 'package:flutter/material.dart';

import '../../models/song.dart';

/// Shared data passed to every player theme.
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

  const PlayerThemeData({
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

/// Theme metadata used by the picker.
class PlayerThemeInfo {
  final int index;
  final String nameAr;
  final String nameEn;
  final String subtitleAr;
  final IconData icon;

  const PlayerThemeInfo({
    required this.index,
    required this.nameAr,
    required this.nameEn,
    required this.subtitleAr,
    required this.icon,
  });
}

const List<PlayerThemeInfo> kPlayerThemes = [
  PlayerThemeInfo(
    index: 0,
    nameAr: 'فينيل كلاسيكي',
    nameEn: 'Vinyl Classic',
    subtitleAr: 'قرص دوّار ذهبي',
    icon: Icons.album,
  ),
  PlayerThemeInfo(
    index: 1,
    nameAr: 'بوستر سينمائي',
    nameEn: 'Poster Card',
    subtitleAr: 'غلاف كبير وقوس تقدم',
    icon: Icons.image,
  ),
  PlayerThemeInfo(
    index: 2,
    nameAr: 'موجة ناعمة',
    nameEn: 'Soft Blob',
    subtitleAr: 'دائرة وموجة انسيابية',
    icon: Icons.blur_on,
  ),
  PlayerThemeInfo(
    index: 3,
    nameAr: 'كاسيت',
    nameEn: 'Cassette',
    subtitleAr: 'شريط كلاسيكي وذراع',
    icon: Icons.radio,
  ),
  PlayerThemeInfo(
    index: 4,
    nameAr: 'زجاج مضيء',
    nameEn: 'Glass Frame',
    subtitleAr: 'لوحة زجاجية زرقاء',
    icon: Icons.layers,
  ),
  PlayerThemeInfo(
    index: 5,
    nameAr: 'بطاقات مكدسة',
    nameEn: 'Stacked Cards',
    subtitleAr: 'بطاقات متراكبة',
    icon: Icons.view_carousel,
  ),
];

/// Formats a duration as mm:ss.
String fmtDuration(Duration d) =>
    '${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
