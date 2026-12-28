import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/feature_strings.dart';
import '../core/helpers/format_helpers.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sleep_timer_provider.dart';

class SleepTimerScreen extends StatelessWidget {
  const SleepTimerScreen({super.key});

  static const List<int> _minutes = [5, 10, 15, 30, 45, 60, 90, 120];

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<SleepTimerProvider>();
    final hasSong =
        context.select<PlayerProvider, bool>((p) => p.currentSong != null);
    final lang = context.watch<SettingsProvider>().language;
    final scheme = Theme.of(context).colorScheme;
    final ar = lang == 'ar';
    String t(String key) => FeatureStrings.tr(key, lang);

    void confirm() {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t('sleep_set'))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(t('sleep_timer'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primary.withValues(alpha: 0.30),
                  scheme.surface,
                ],
              ),
              border: Border.all(color: scheme.primary.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.primary.withValues(alpha: 0.16),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Icon(
                    timer.active ? Icons.bedtime : Icons.bedtime_outlined,
                    size: 44,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                if (timer.active) ...[
                  Text(
                    timer.mode == SleepMode.endOfSong
                        ? t('sleep_at_song_end')
                        : t('sleep_active'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: scheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    fmtDuration(timer.remaining),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonalIcon(
                    onPressed: timer.cancel,
                    icon: const Icon(Icons.close),
                    label: Text(t('sleep_cancel')),
                  ),
                ] else
                  Text(
                    hasSong
                        ? (ar
                            ? 'اختار بعد كم يوقف التشغيل'
                            : 'Choose when playback stops')
                        : t('sleep_need_playing'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.15,
            children: [
              for (final m in _minutes)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: hasSong
                        ? () {
                            timer.startDuration(Duration(minutes: m));
                            confirm();
                          }
                        : null,
                    child: Ink(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: scheme.surface.withValues(alpha: 0.6),
                        border: Border.all(
                          color: scheme.onSurface.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$m',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: hasSong
                                  ? scheme.primary
                                  : scheme.onSurface.withValues(alpha: 0.35),
                            ),
                          ),
                          Text(
                            t('sleep_min'),
                            style: TextStyle(
                              fontSize: 11,
                              color: scheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: hasSong
                  ? () {
                      timer.startEndOfSong();
                      confirm();
                    }
                  : null,
              child: Ink(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: scheme.surface.withValues(alpha: 0.6),
                  border: Border.all(
                    color: scheme.onSurface.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.music_note, color: scheme.primary),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        t('sleep_end_of_song'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 16, 6, 0),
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
