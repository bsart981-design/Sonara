import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'providers/equalizer_provider.dart';
import 'providers/library_provider.dart';
import 'providers/player_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/sleep_timer_provider.dart';
import 'services/audio_fx_engine.dart';
import 'services/favorites_service.dart';
import 'services/music_scanner.dart';
import 'services/player_service.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.sonara.sonara.channel.playback',
    androidNotificationChannelName: 'SONARA playback',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: false,
    androidNotificationIcon: 'mipmap/ic_launcher',
  );
  // The real playback player must be created FIRST, otherwise the
  // background handler binds to another player and the notification
  // never appears.
  PlayerService.instance.player;
  // Without this, Android hides the playback notification (and the
  // lock-screen controls) and kills playback in the background.
  await Permission.notification.request();
  final prefs = await SharedPreferences.getInstance();
  final settings = await SettingsService.create();
  final favorites = await FavoritesService.create();

  final fx = AudioFxEngine();
  final eqProvider = EqualizerProvider(prefs, fx);
  final playerProvider = PlayerProvider(
    prefs,
    fx.pipeline,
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
