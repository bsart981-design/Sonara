import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/library_provider.dart';
import 'providers/settings_provider.dart';
import 'services/favorites_service.dart';
import 'services/music_scanner.dart';
import 'services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsService.create();
  final favorites = await FavoritesService.create();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(settings)),
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(MusicScanner(), favorites)..init(),
        ),
      ],
      child: const SonaraApp(),
    ),
  );
}
