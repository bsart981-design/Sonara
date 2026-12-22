import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../core/constants/feature_strings.dart';
import '../core/constants/settings_strings.dart';
import '../core/helpers/format_helpers.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sleep_timer_provider.dart';
import '../services/permission_service.dart';
import 'equalizer_screen.dart';
import 'sleep_timer_screen.dart';
import 'themes_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  bool? _notifGranted;
  bool _scanning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadNotif();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadNotif();
  }

  Future<void> _loadNotif() async {
    final granted = await PermissionService.isNotificationGranted();
    if (mounted) setState(() => _notifGranted = granted);
  }

  Future<void> _requestNotif() async {
    final granted = await PermissionService.requestNotification();
    if (mounted) setState(() => _notifGranted = granted);
  }

  Future<void> _rescan(LibraryProvider lib, String lang) async {
    setState(() => _scanning = true);
    await lib.refresh(ask: true);
    if (!mounted) return;
    setState(() => _scanning = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${SettingsStrings.tr('rescan_done', lang)}: ${lib.songs.length}',
          ),
        ),
      );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final lib = context.watch<LibraryProvider>();
    final sleep = context.watch<SleepTimerProvider>();
    final lang = s.language;
    String t(String key) => SettingsStrings.tr(key, lang);
    String f(String key) => FeatureStrings.tr(key, lang);
    final musicOk = lib.status != LibraryStatus.needsPermission;

    return Scaffold(
      appBar: AppBar(title: Text(t('settings'))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _Section(t('section_appearance')),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(AppStrings.tr('appearance', lang)),
            subtitle: Text(s.palette.name(lang)),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _push(const ThemesScreen()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.tr('language', lang),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'ar',
                      label: Text(AppStrings.tr('arabic', lang)),
                    ),
                    ButtonSegment(
                      value: 'en',
                      label: Text(AppStrings.tr('english', lang)),
                    ),
                  ],
                  selected: {lang},
                  onSelectionChanged: (v) => s.setLanguage(v.first),
                ),
              ],
            ),
          ),
          _Section(f('section_playback')),
          ListTile(
            leading: const Icon(Icons.equalizer),
            title: Text(f('equalizer')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _push(const EqualizerScreen()),
          ),
          ListTile(
            leading: Icon(
              sleep.active ? Icons.bedtime : Icons.bedtime_outlined,
              color: sleep.active ? Theme.of(context).colorScheme.primary : null,
            ),
            title: Text(f('sleep_timer')),
            subtitle: sleep.active
                ? Text(
                    '${f('sleep_active')} ${fmtDuration(sleep.remaining)}',
                  )
                : null,
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _push(const SleepTimerScreen()),
          ),
          _Section(t('section_library')),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: Text(t('rescan')),
            subtitle: Text(
              '${lib.songs.length} ${AppStrings.tr('songs_word', lang)} • '
              '${lib.albums.length} ${AppStrings.tr('albums_word', lang)} • '
              '${lib.artists.length} ${AppStrings.tr('nav_artists', lang)}',
            ),
            trailing: _scanning
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : null,
            onTap: _scanning ? null : () => _rescan(lib, lang),
          ),
          _Section(t('section_permissions')),
          ListTile(
            leading: const Icon(Icons.library_music_outlined),
            title: Text(t('music_access')),
            trailing: _StatusChip(
              ok: musicOk,
              okLabel: t('granted'),
              badLabel: t('not_granted'),
            ),
            onTap: musicOk ? null : () => lib.refresh(ask: true),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: Text(t('notif_access')),
            trailing: _notifGranted == null
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : _StatusChip(
                    ok: _notifGranted!,
                    okLabel: t('granted'),
                    badLabel: t('not_granted'),
                  ),
            onTap: _notifGranted == false ? _requestNotif : null,
          ),
          _Section(t('section_lockscreen')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(t('lockscreen_help')),
          ),
          ListTile(
            leading: const Icon(Icons.settings_applications_outlined),
            title: Text(t('open_app_settings')),
            subtitle: Text(t('open_app_settings_sub')),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: PermissionService.openSettings,
          ),
          _Section(t('section_about')),
          ListTile(
            leading: const Icon(Icons.album_outlined),
            title: const Text(AppConstants.appName),
            subtitle: Text(t('about_desc')),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(t('version')),
            trailing: const Text(AppConstants.version),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;

  const _Section(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool ok;
  final String okLabel;
  final String badLabel;

  const _StatusChip({
    required this.ok,
    required this.okLabel,
    required this.badLabel,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = ok ? scheme.primary : scheme.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        ok ? okLabel : badLabel,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
