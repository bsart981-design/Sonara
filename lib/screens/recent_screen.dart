import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/settings_provider.dart';
import 'song_list_screen.dart';

class RecentScreen extends StatelessWidget {
  const RecentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    return SongListScreen(
      title: AppStrings.tr('recent', lang),
      emptyText: AppStrings.tr('no_recent', lang),
      selector: (lib) => lib.recentSongs,
    );
  }
}
