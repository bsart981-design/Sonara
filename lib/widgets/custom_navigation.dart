import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';

class CustomNavigation extends StatelessWidget {
  final int currentIndex;
  final String lang;
  final ValueChanged<int> onChanged;

  const CustomNavigation({
    super.key,
    required this.currentIndex,
    required this.lang,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: ColoredBox(
        color: scheme.surface,
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: onChanged,
          backgroundColor: Colors.transparent,
          elevation: 0,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: AppStrings.tr('nav_home', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.library_music_outlined),
              selectedIcon: const Icon(Icons.library_music),
              label: AppStrings.tr('nav_songs', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.album_outlined),
              selectedIcon: const Icon(Icons.album),
              label: AppStrings.tr('nav_albums', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: AppStrings.tr('nav_artists', lang),
            ),
            NavigationDestination(
              icon: const Icon(Icons.search),
              selectedIcon: const Icon(Icons.search),
              label: AppStrings.tr('nav_search', lang),
            ),
          ],
        ),
      ),
    );
  }
}
