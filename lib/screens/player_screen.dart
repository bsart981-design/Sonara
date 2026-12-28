import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/constants/feature_strings.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sleep_timer_provider.dart';
import '../widgets/dynamic_background.dart';
import '../widgets/edit_song_sheet.dart';
import 'equalizer_screen.dart';
import 'player_styles/player_style_view.dart';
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

    final topPad = kToolbarHeight + MediaQuery.of(context).padding.top + 8;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down, size: 32),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(AppStrings.tr('now_playing', lang)),
        actions: [
          IconButton(
            tooltip: lang == 'ar' ? 'تعديل الأغنية' : 'Edit song',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => showEditSongSheet(context, song),
          ),
          IconButton(
            tooltip: FeatureStrings.tr('equalizer', lang),
            icon: const Icon(Icons.equalizer),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EqualizerScreen()),
            ),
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
      body: DynamicBackground(
        albumId: song.albumId,
        palette: palette,
        enabled: settings.dynamicBackground,
        child: SafeArea(
          top: false,
          child: PlayerStyleView(
            player: player,
            song: song,
            palette: palette,
            lang: lang,
            topPad: topPad,
          ),
        ),
      ),
    );
  }
}
