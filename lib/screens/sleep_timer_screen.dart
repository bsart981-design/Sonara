import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/feature_strings.dart';
import '../core/helpers/format_helpers.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sleep_timer_provider.dart';

class SleepTimerScreen extends StatelessWidget {
  const SleepTimerScreen({super.key});

  static const List<int> _minutes = [15, 30, 45, 60, 90];

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<SleepTimerProvider>();
    final hasSong =
        context.select<PlayerProvider, bool>((p) => p.currentSong != null);
    final lang = context.watch<SettingsProvider>().language;
    final scheme = Theme.of(context).colorScheme;
    String t(String key) => FeatureStrings.tr(key, lang);

    void confirm() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t('sleep_set'))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(t('sleep_timer'))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (timer.active)
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: scheme.primary.withValues(alpha: 0.4),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    timer.mode == SleepMode.endOfSong
                        ? t('sleep_at_song_end')
                        : t('sleep_active'),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    fmtDuration(timer.remaining),
                    style: TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonal(
                    onPressed: timer.cancel,
                    child: Text(t('sleep_cancel')),
                  ),
                ],
              ),
            )
          else if (!hasSong)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(t('sleep_need_playing')),
            ),
          for (final m in _minutes)
            ListTile(
              enabled: hasSong,
              leading: const Icon(Icons.timer_outlined),
              title: Text('$m ${t('sleep_min')}'),
              onTap: () {
                timer.startDuration(Duration(minutes: m));
                confirm();
              },
            ),
          ListTile(
            enabled: hasSong,
            leading: const Icon(Icons.music_note),
            title: Text(t('sleep_end_of_song')),
            onTap: () {
              timer.startEndOfSong();
              confirm();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              t('sleep_hint'),
              style: TextStyle(
                fontSize: 12,
                color: scheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
