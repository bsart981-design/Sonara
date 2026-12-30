import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/song.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../services/pro_features.dart';

class ProScreen extends StatefulWidget {
  const ProScreen({super.key});

  @override
  State<ProScreen> createState() => _ProScreenState();
}

class _ProScreenState extends State<ProScreen> {
  // إحداثيات الخرطوم افتراضيًا
  static const _lat = 15.5007;
  static const _lng = 32.5599;

  bool _adhanPause = false;
  bool _party = false;
  bool _torchOn = false;
  bool _clipping = false;
  Timer? _adhanTimer;
  Timer? _partyTimer;
  bool _pausedForAdhan = false;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _adhanPause = prefs.getBool('adhan_pause') ?? false);
    if (_adhanPause) _startAdhanWatch();
  }

  @override
  void dispose() {
    _adhanTimer?.cancel();
    _partyTimer?.cancel();
    if (_torchOn) ProFeatures.setTorch(false);
    super.dispose();
  }

  void _startAdhanWatch() {
    _adhanTimer?.cancel();
    _adhanTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!mounted) return;
      final player = context.read<PlayerProvider>();
      final now = DateTime.now();
      final times = ProFeatures.prayerTimes(now, _lat, _lng);
      final inAdhan = times.entries.any((e) =>
          e.key != 'الشروق' &&
          now.difference(e.value).inSeconds >= 0 &&
          now.difference(e.value).inMinutes < 3);
      if (inAdhan && player.playing) {
        _pausedForAdhan = true;
        player.togglePlay();
      } else if (!inAdhan && _pausedForAdhan && !player.playing) {
        _pausedForAdhan = false;
        player.togglePlay();
      }
    });
  }

  Future<void> _setAdhanPause(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('adhan_pause', value);
    if (!mounted) return;
    setState(() => _adhanPause = value);
    if (value) {
      _startAdhanWatch();
    } else {
      _adhanTimer?.cancel();
    }
  }

  void _setParty(bool value) {
    setState(() => _party = value);
    _partyTimer?.cancel();
    if (value) {
      _partyTimer = Timer.periodic(const Duration(milliseconds: 450), (_) {
        _torchOn = !_torchOn;
        ProFeatures.setTorch(_torchOn);
      });
    } else if (_torchOn) {
      _torchOn = false;
      ProFeatures.setTorch(false);
    }
  }

  Future<void> _shareClip() async {
    final player = context.read<PlayerProvider>();
    final song = player.currentSong;
    if (song == null) {
      _snack('شغّل أغنية أول');
      return;
    }
    setState(() => _clipping = true);
    final start = player.position;
    final path = await ProFeatures.trimClip(
        song.path, start, const Duration(seconds: 30));
    if (!mounted) return;
    setState(() => _clipping = false);
    if (path == null) {
      _snack('القص لسه ما اتربط في ملف الإعدادات');
      return;
    }
    await Share.shareXFiles([XFile(path)],
        text: '${song.title} - ${song.artist}');
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _playList(List<Song> songs, int index) {
    if (songs.isEmpty) return;
    context.read<PlayerProvider>().playQueue(songs, index);
  }

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    final songs = lib.songs;
    final duplicates = ProFeatures.duplicates(songs);
    final unknown = ProFeatures.unknownSongs(songs);
    final next = ProFeatures.nextPrayer(_lat, _lng);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('ميزات SONARA Pro')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: ListTile(
              leading: const Icon(Icons.shuffle, size: 32),
              title: const Text('خلط ذكي',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text(
                  'ما في فنان يتكرر ورا بعض، والسمعتو قريب بيتأخر'),
              trailing: FilledButton(
                onPressed: songs.isEmpty
                    ? null
                    : () => _playList(
                        ProFeatures.smartShuffle(songs), 0),
                child: const Text('شغّل'),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.content_cut, size: 32),
              title: const Text('مقطع حالة واتساب',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(player.currentSong == null
                  ? 'شغّل أغنية واقص 30 ثانية من مكانك الحالي'
                  : '30 ثانية من ${player.currentSong!.title} من مكانك الحالي'),
              trailing: _clipping
                  ? const CircularProgressIndicator()
                  : FilledButton(
                      onPressed: _shareClip,
                      child: const Text('اقص وشارك'),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.mosque, size: 32),
              title: const Text('إيقاف وقت الأذان',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(next == null
                  ? 'مواقيت الخرطوم، بيوقف 3 دقائق ويرجع يكمل'
                  : 'الأذان الجاي: ${next.key} '
                      '${TimeOfDay.fromDateTime(next.value).format(context)}'),
              value: _adhanPause,
              onChanged: _setAdhanPause,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.celebration, size: 32),
              title: const Text('وضع الزفة',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('فلاش التلفون ينبض مع التشغيل'),
              value: _party,
              onChanged: _setParty,
            ),
          ),
          const SizedBox(height: 20),
          Text('تنظيف المكتبة',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.copy_all),
              title: Text('أغاني مكررة (${duplicates.length} مجموعة)'),
              children: [
                if (duplicates.isEmpty)
                  const ListTile(title: Text('ما في تكرار، مكتبتك نضيفة')),
                for (final group in duplicates)
                  for (final song in group)
                    ListTile(
                      dense: true,
                      title: Text(song.title),
                      subtitle: Text(song.artist),
                      trailing: const Icon(Icons.play_arrow),
                      onTap: () => _playList(group, group.indexOf(song)),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ExpansionTile(
              leading: const Icon(Icons.help_outline),
              title: Text('أغاني مجهولة (${unknown.length})'),
              subtitle: const Text('عدّل اسمها وفنانها من خيارات الأغنية'),
              children: [
                if (unknown.isEmpty)
                  const ListTile(title: Text('ما في أغاني مجهولة')),
                for (final song in unknown)
                  ListTile(
                    dense: true,
                    title: Text(song.title),
                    subtitle: Text(song.artist),
                    trailing: const Icon(Icons.play_arrow),
                    onTap: () =>
                        _playList(unknown, unknown.indexOf(song)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
