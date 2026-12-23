import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/constants/feature_strings.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sleep_timer_provider.dart';
import '../widgets/audio_visualizer.dart';
import '../widgets/music_controls.dart';
import '../widgets/seek_bar.dart';
import '../widgets/vinyl_player.dart';

// استيرادات ملفات الثيمات من الجذر الرئيسي (root)
import '../../blob_theme.dart';
import '../../cassette_theme.dart';
import '../../glass_theme.dart';
import '../../player_theme_data.dart';
import '../../player_theme_picker.dart';
import '../../poster_theme.dart';
import '../../stacked_theme.dart';

// المعادل ومؤقت النوم من نفس المجلد
import 'equalizer_screen.dart';
import 'sleep_timer_screen.dart';

Future<void> openPlayer(BuildContext context) {
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => const PlayerScreen(),
      transitionDuration: const Duration(milliseconds: 350),
      transitionsBuilder: (_, animation, __, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
  );
}

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  static const List<double> _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  static String _speedLabel(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}x' : '${v}x';

  static Future<void> _showThemePicker(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                'اختر ثيم المشغل',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              PlayerThemePicker(
                currentIndex: settings.playerThemeIndex,
                onChanged: (i) => settings.setPlayerTheme(i),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final settings = context.watch<SettingsProvider>();
    final sleepActive =
        context.select<SleepTimerProvider, bool>((s) => s.active);
    final lang = settings.language;
    final palette = settings.palette;
    final scheme = Theme.of(context).colorScheme;
    final song = player.currentSong;

    if (song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(AppStrings.tr('nothing_playing', lang))),
      );
    }

    final isFav =
        context.select<LibraryProvider, bool>((l) => l.isFavorite(song.id));
    final width = MediaQuery.of(context).size.width;
    final stage = math.min(width - 32, 380.0);
    final topPad = kToolbarHeight + MediaQuery.of(context).padding.top + 8;
    final themeIndex = settings.playerThemeIndex;

    final data = PlayerThemeData(
      song: song,
      playing: player.playing,
      position: player.position,
      duration: song.duration,
      isFav: isFav,
      shuffle: player.shuffle,
      loopLabel: player.loopMode.name,
      accent: palette.primary,
      background: palette.background,
      onTogglePlay: player.togglePlay,
      onNext: player.next,
      onPrevious: player.previous,
      onToggleFav: () =>
          context.read<LibraryProvider>().toggleFavorite(song.id),
      onCycleRepeat: player.cycleRepeat,
      onToggleShuffle: () => player.setShuffle(!player.shuffle),
      onSeek: player.seek,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: themeIndex == 0 ? Colors.transparent : scheme.surface,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 32),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(AppStrings.tr('now_playing', lang)),
        actions: [
          IconButton(
            tooltip: FeatureStrings.tr('equalizer', lang),
            icon: const Icon(Icons.equalizer),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EqualizerScreen()),
            ),
          ),
          IconButton(
            tooltip: lang == 'ar' ? 'ثيم المشغل' : 'Player theme',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => _showThemePicker(context),
          ),
          IconButton(
            tooltip: FeatureStrings.tr('sleep_timer', lang),
            icon: Icon(
              sleepActive ? Icons.bedtime : Icons.bedtime_outlined,
              color: sleepActive ? scheme.primary : null,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SleepTimerScreen()),
            ),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: switch (themeIndex) {
          1 => PosterPlayerTheme(key: const ValueKey(1), d: data),
          2 => BlobPlayerTheme(key: const ValueKey(2), d: data),
          3 => CassettePlayerTheme(key: const ValueKey(3), d: data),
          4 => GlassPlayerTheme(key: const ValueKey(4), d: data),
          5 => StackedPlayerTheme(key: const ValueKey(5), d: data),
          _ => Container(
              key: const ValueKey(0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    palette.primary.withValues(alpha: 0.28),
                    palette.background,
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(16, topPad, 16, 24),
                  children: [
                    Center(
                      child: VinylPlayer(
                        albumId: song.albumId,
                        playing: player.playing,
                        size: stage,
                        accent: palette.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                song.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppStrings.nameOrUnknown(song.artist, lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  color:
                                      scheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          iconSize: 28,
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: isFav ? scheme.primary : null,
                          ),
                          onPressed: () => context
                              .read<LibraryProvider>()
                              .toggleFavorite(song.id),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    AudioVisualizer(
                      playing: player.playing,
                      color: palette.primary,
                      height: 44,
                    ),
                    const SizedBox(height: 4),
                    SeekBar(
                      positionStream: player.positionStream,
                      total: song.duration,
                      onSeek: player.seek,
                    ),
                    const SizedBox(height: 8),
                    const MusicControls(),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          player.volume == 0
                              ? Icons.volume_off
                              : Icons.volume_up,
                          color: scheme.onSurface.withValues(alpha: 0.7),
                        ),
                        Expanded(
                          child: Slider(
                            value: player.volume.clamp(0.0, 1.0).toDouble(),
                            onChanged: player.setVolume,
                          ),
                        ),
                        PopupMenuButton<double>(
                          tooltip: AppStrings.tr('speed', lang),
                          initialValue: player.speed,
                          onSelected: player.setSpeed,
                          itemBuilder: (_) => [
                            for (final v in _speeds)
                              PopupMenuItem(
                                  value: v, child: Text(_speedLabel(v))),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.speed),
                                const SizedBox(width: 6),
                                Text(
                                  _speedLabel(player.speed),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        },
      ),
    );
  }
}
