import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/equalizer_provider.dart';
import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sleep_timer_provider.dart';
import 'services/favorites_service.dart';
import 'services/music_scanner.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.sonara.sonara.channel.audio',
    androidNotificationChannelName: 'SONARA playback',
    androidNotificationOngoing: true,
  );
  final prefs = await SharedPreferences.getInstance();
  final settings = await SettingsService.create();
  final favorites = await FavoritesService.create();

  final equalizer = AndroidEqualizer();
  final eqProvider = EqualizerProvider(prefs, equalizer);
  final playerProvider = PlayerProvider(
    prefs,
    equalizer,
    onSourceLoaded: eqProvider.ensureLoaded,
  );
  final sleepProvider = SleepTimerProvider(playerProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(settings)),
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(MusicScanner(), favorites)..init(),
        ),
        ChangeNotifierProvider<PlayerProvider>.value(value: playerProvider),
        ChangeNotifierProvider<EqualizerProvider>.value(value: eqProvider),
        ChangeNotifierProvider<SleepTimerProvider>.value(value: sleepProvider),
      ],
      child: const SonaraApp(),
    ),
  );
}
