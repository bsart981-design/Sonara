import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../widgets/custom_navigation.dart';
import 'albums_screen.dart';
import 'artists_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onSeeAllSongs: () => setState(() => _index = 1)),
          const LibraryScreen(),
          const AlbumsScreen(),
          const ArtistsScreen(),
          const SearchScreen(),
        ],
      ),
      bottomNavigationBar: CustomNavigation(
        currentIndex: _index,
        lang: lang,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}
