import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/helpers.dart';
import '../services/library_provider.dart';
import '../services/user_data_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserDataProvider>();
    final lib = context.read<LibraryProvider>();
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Theme', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto),
                label: Text('Auto'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode),
                label: Text('Dark'),
              ),
            ],
            selected: {user.themeMode},
            onSelectionChanged: (s) => user.setThemeMode(s.first),
          ),
          const SizedBox(height: 28),
          Text('Accent color', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (var i = 0; i < UserDataProvider.accents.length; i++)
                GestureDetector(
                  onTap: () => user.setAccent(i),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: UserDataProvider.accents[i],
                    child: user.accentIndex == i
                        ? const Icon(Icons.check, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 28),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.refresh),
            title: const Text('Rescan library'),
            subtitle: const Text('Look for new or removed songs'),
            onTap: () async {
              await lib.load();
              if (context.mounted) {
                snack(context, '${lib.songs.length} songs found');
              }
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.info_outline, color: cs.primary),
            title: const Text('About Sonara'),
            subtitle: const Text('Version 1.0.0'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Sonara',
              applicationVersion: '1.0.0',
              applicationIcon: Icon(Icons.graphic_eq, color: cs.primary),
              children: const [
                Text('A professional offline music player built with Flutter.'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
