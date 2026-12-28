import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_languages.dart';
import '../core/helpers/format_helpers.dart';
import '../l10n/l10n.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/sleep_timer_provider.dart';
import '../services/permission_service.dart';
import '../widgets/vinyl_disc.dart';
import 'equalizer_screen.dart';
import 'language_screen.dart';
import 'sleep_timer_screen.dart';
import 'themes_screen.dart';
import 'visualizer_screen.dart';

class _Entry {
  final IconData icon;
  final String title;
  final String? subtitle;
  final String section;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool quick;

  const _Entry({
    required this.icon,
    required this.title,
    required this.section,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.quick = false,
  });
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  final TextEditingController _search = TextEditingController();
  String _query = '';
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
    _search.dispose();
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

  Future<void> _rescan(LibraryProvider lib, String Function(String) t) async {
    setState(() => _scanning = true);
    await lib.refresh(ask: true);
    if (!mounted) return;
    setState(() => _scanning = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${t('rescan_done')}: ${lib.songs.length}'),
        ),
      );
  }

  void _push(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  List<_Entry> _entries(
    SettingsProvider s,
    LibraryProvider lib,
    SleepTimerProvider sleep,
    String lang,
    String Function(String) t,
  ) {
    const spinner = SizedBox(
      width: 22,
      height: 22,
      child: CircularProgressIndicator(strokeWidth: 2.5),
    );
    final musicOk = lib.status != LibraryStatus.needsPermission;
    final counts = '${lib.songs.length} ${t('songs_word')} • '
        '${lib.albums.length} ${t('albums_word')} • '
        '${lib.artists.length} ${t('nav_artists')}';

    return [
      _Entry(
        icon: Icons.palette_outlined,
        title: t('themes'),
        subtitle: s.palette.name(lang),
        section: t('section_appearance'),
        quick: true,
        onTap: () => _push(const ThemesScreen()),
      ),
      _Entry(
        icon: Icons.translate,
        title: t('language'),
        subtitle: languageOf(lang).nativeName,
        section: t('section_language'),
        quick: true,
        onTap: () => _push(const LanguageScreen()),
      ),
      _Entry(
        icon: Icons.equalizer,
        title: t('equalizer'),
        subtitle: t('equalizer_sub'),
        section: t('section_playback'),
        quick: true,
        onTap: () => _push(const EqualizerScreen()),
      ),
      _Entry(
        icon: Icons.graphic_eq,
        title: lang == 'ar' ? 'المؤثرات المرئية' : 'Visualizer',
        subtitle: s.visualizerType.label,
        section: t('section_appearance'),
        quick: true,
        onTap: () => _push(const VisualizerScreen()),
      ),
      _Entry(
        icon: sleep.active ? Icons.bedtime : Icons.bedtime_outlined,
        title: t('sleep_timer'),
        subtitle: sleep.active
            ? '${t('sleep_active')} ${fmtDuration(sleep.remaining)}'
            : t('sleep_sub'),
        section: t('section_playback'),
        quick: true,
        onTap: () => _push(const SleepTimerScreen()),
      ),
      _Entry(
        icon: Icons.image_outlined,
        title: t('dynamic_bg'),
        subtitle: t('dynamic_bg_sub'),
        section: t('section_appearance'),
        trailing: Switch(
          value: s.dynamicBackground,
          onChanged: s.setDynamicBackground,
        ),
        onTap: () => s.setDynamicBackground(!s.dynamicBackground),
      ),
      _Entry(
        icon: Icons.refresh,
        title: t('rescan'),
        subtitle: counts,
        section: t('section_library'),
        trailing: _scanning ? spinner : null,
        onTap: _scanning ? null : () => _rescan(lib, t),
      ),
      _Entry(
        icon: Icons.library_music_outlined,
        title: t('music_access'),
        section: t('section_permissions'),
        trailing: _StatusChip(
          ok: musicOk,
          okLabel: t('granted'),
          badLabel: t('not_granted'),
        ),
        onTap: musicOk ? null : () => lib.refresh(ask: true),
      ),
      _Entry(
        icon: Icons.notifications_outlined,
        title: t('notif_access'),
        section: t('section_permissions'),
        trailing: _notifGranted == null
            ? spinner
            : _StatusChip(
                ok: _notifGranted!,
                okLabel: t('granted'),
                badLabel: t('not_granted'),
              ),
        onTap: _notifGranted == false ? _requestNotif : null,
      ),
      _Entry(
        icon: Icons.lock_outline,
        title: t('section_lockscreen'),
        subtitle: t('lockscreen_help'),
        section: t('section_lockscreen'),
      ),
      _Entry(
        icon: Icons.settings_applications_outlined,
        title: t('open_app_settings'),
        subtitle: t('open_app_settings_sub'),
        section: t('section_lockscreen'),
        onTap: PermissionService.openSettings,
      ),
      _Entry(
        icon: Icons.album_outlined,
        title: AppConstants.appName,
        subtitle: t('about_desc'),
        section: t('section_about'),
      ),
      _Entry(
        icon: Icons.info_outline,
        title: t('version'),
        section: t('section_about'),
        trailing: const Text(AppConstants.version),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final lib = context.watch<LibraryProvider>();
    final sleep = context.watch<SleepTimerProvider>();
    final lang = s.language;
    String t(String key) => L10n.tr(key, lang);
    final scheme = Theme.of(context).colorScheme;
    final entries = _entries(s, lib, sleep, lang, t);
    final q = _query.trim().toLowerCase();

    return Scaffold(
      appBar: AppBar(title: Text(t('settings'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          TextField(
            controller: _search,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: t('settings_search_hint'),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (q.isEmpty)
            ..._dashboard(scheme, s, lib, lang, t, entries)
          else
            ..._results(entries, q, t),
        ],
      ),
    );
  }

  List<Widget> _dashboard(
    ColorScheme scheme,
    SettingsProvider s,
    LibraryProvider lib,
    String lang,
    String Function(String) t,
    List<_Entry> entries,
  ) {
    final quick = entries.where((e) => e.quick).toList();
    final sections = <String, List<_Entry>>{};
    for (final e in entries.where((e) => !e.quick)) {
      sections.putIfAbsent(e.section, () => <_Entry>[]).add(e);
    }
    return [
      _header(scheme, s, lib, lang, t),
      const SizedBox(height: 16),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.45,
        children: [for (final e in quick) _QuickTile(entry: e)],
      ),
      for (final section in sections.entries) ...[
        const SizedBox(height: 20),
        _SectionCard(title: section.key, entries: section.value),
      ],
    ];
  }

  List<Widget> _results(
    List<_Entry> entries,
    String q,
    String Function(String) t,
  ) {
    final hits = entries
        .where((e) =>
            '${e.title} ${e.subtitle ?? ''} ${e.section}'
                .toLowerCase()
                .contains(q))
        .toList();
    if (hits.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(32),
          child: Center(child: Text(t('settings_no_match'))),
        ),
      ];
    }
    return [_SectionCard(title: null, entries: hits)];
  }

  Widget _header(
    ColorScheme scheme,
    SettingsProvider s,
    LibraryProvider lib,
    String lang,
    String Function(String) t,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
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
      child: Row(
        children: [
          VinylDisc(size: 76, spinning: true, centerColor: scheme.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${t('version')} ${AppConstants.version}',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _InfoChip(
                      icon: Icons.palette_outlined,
                      label: s.palette.name(lang),
                    ),
                    _InfoChip(
                      icon: Icons.translate,
                      label: languageOf(lang).nativeName,
                    ),
                    _InfoChip(
                      icon: Icons.music_note,
                      label: '${lib.songs.length} ${t('songs_word')}',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.primary),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  final _Entry entry;

  const _QuickTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: entry.onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary.withValues(alpha: 0.18),
                scheme.surface,
              ],
            ),
            border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: 0.16),
                ),
                child: Icon(entry.icon, color: scheme.primary),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    entry.subtitle ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String? title;
  final List<_Entry> entries;

  const _SectionCard({required this.title, required this.entries});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
            child: Text(
              title!,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: scheme.primary,
              ),
            ),
          ),
        Container(
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: scheme.onSurface.withValues(alpha: 0.08),
            ),
          ),
          child: Column(
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                _EntryTile(entry: entries[i]),
                if (i < entries.length - 1)
                  const Divider(height: 1, indent: 70, endIndent: 16),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EntryTile extends StatelessWidget {
  final _Entry entry;

  const _EntryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurface.withValues(alpha: 0.6);
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: entry.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(entry.icon, color: scheme.primary, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (entry.subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        entry.subtitle!,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ),
                ],
              ),
            ),
            if (entry.trailing != null)
              entry.trailing!
            else if (entry.onTap != null)
              Icon(Icons.arrow_forward_ios, size: 14, color: muted),
          ],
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
