import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../core/helpers.dart';
import '../services/player_service.dart';
import '../services/user_data_provider.dart';
import '../widgets/cover_art.dart';
import '../widgets/queue_sheet.dart';
import 'equalizer_screen.dart';

void openPlayer(BuildContext context) {
  Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (_, __, ___) => const PlayerScreen(),
      transitionDuration: const Duration(milliseconds: 320),
      transitionsBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  void _togglePlay(PlayerState? st) {
    final p = PlayerService.instance.player;
    final done = st?.processingState == ProcessingState.completed;
    if (done) {
      p.seek(Duration.zero, index: 0);
      p.play();
    } else if (st?.playing ?? false) {
      p.pause();
    } else {
      p.play();
    }
  }

  void _speedSheet(BuildContext context) {
    final p = PlayerService.instance.player;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Playback speed',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              StreamBuilder<double>(
                stream: p.speedStream,
                initialData: p.speed,
                builder: (c, s) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0]
                      .map((v) => ChoiceChip(
                            label: Text('${v}x'),
                            selected: (s.data ?? 1.0) == v,
                            onSelected: (_) => p.setSpeed(v),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _sleepSheet(BuildContext context) {
    final svc = PlayerService.instance;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(8),
                child: Text('Sleep timer',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              for (final m in [10, 15, 30, 45, 60, 90])
                ListTile(
                  leading: const Icon(Icons.bedtime_outlined),
                  title: Text('$m minutes'),
                  onTap: () {
                    svc.setSleepTimer(Duration(minutes: m));
                    Navigator.pop(ctx);
                    snack(context, 'Music will stop in $m minutes');
                  },
                ),
              if (svc.sleepEnd != null)
                ListTile(
                  leading: const Icon(Icons.timer_off_outlined),
                  title: const Text('Turn off timer'),
                  onTap: () {
                    svc.setSleepTimer(null);
                    Navigator.pop(ctx);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final svc = PlayerService.instance;
    final p = svc.player;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        final song = svc.currentSong;
        if (song == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Nothing playing')),
          );
        }
        final fav = context
            .select<UserDataProvider, bool>((u) => u.isFavorite(song.id));

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [cs.primaryContainer, cs.surface],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.keyboard_arrow_down, size: 32),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Expanded(
                          child: Center(
                            child: Text('Now Playing',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.equalizer),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const EqualizerScreen()),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (c, cons) {
                          final s = math.min(
                              math.min(cons.maxWidth, cons.maxHeight - 16),
                              380.0);
                          return Center(
                            child: CoverArt(
                              id: song.id,
                              size: s < 120 ? 120 : s,
                              radius: 28,
                              hq: true,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(song.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(artistName(song.artist),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.bodyLarge),
                            ],
                          ),
                        ),
                        IconButton(
                          iconSize: 30,
                          icon: Icon(
                            fav ? Icons.favorite : Icons.favorite_border,
                            color: fav ? Colors.redAccent : null,
                          ),
                          onPressed: () => context
                              .read<UserDataProvider>()
                              .toggleFavorite(song.id),
                        ),
                      ],
                    ),
                    const _SeekBar(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        StreamBuilder<bool>(
                          stream: p.shuffleModeEnabledStream,
                          builder: (c, s) => IconButton(
                            icon: Icon(Icons.shuffle,
                                color: (s.data ?? false) ? cs.primary : null),
                            onPressed: svc.toggleShuffle,
                          ),
                        ),
                        IconButton(
                          iconSize: 42,
                          icon: const Icon(Icons.skip_previous),
                          onPressed: p.seekToPrevious,
                        ),
                        StreamBuilder<PlayerState>(
                          stream: p.playerStateStream,
                          builder: (c, s) {
                            final st = s.data;
                            final busy = st?.processingState ==
                                    ProcessingState.loading ||
                                st?.processingState ==
                                    ProcessingState.buffering;
                            final done = st?.processingState ==
                                ProcessingState.completed;
                            final showPause = (st?.playing ?? false) && !done;
                            return SizedBox(
                              width: 76,
                              height: 76,
                              child: busy
                                  ? const Padding(
                                      padding: EdgeInsets.all(22),
                                      child: CircularProgressIndicator(),
                                    )
                                  : IconButton.filled(
                                      iconSize: 42,
                                      icon: Icon(showPause
                                          ? Icons.pause
                                          : Icons.play_arrow),
                                      onPressed: () => _togglePlay(st),
                                    ),
                            );
                          },
                        ),
                        IconButton(
                          iconSize: 42,
                          icon: const Icon(Icons.skip_next),
                          onPressed: p.seekToNext,
                        ),
                        StreamBuilder<LoopMode>(
                          stream: p.loopModeStream,
                          builder: (c, s) {
                            final mode = s.data ?? LoopMode.off;
                            return IconButton(
                              icon: Icon(
                                mode == LoopMode.one
                                    ? Icons.repeat_one
                                    : Icons.repeat,
                                color:
                                    mode == LoopMode.off ? null : cs.primary,
                              ),
                              onPressed: svc.cycleLoopMode,
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _Action(
                          icon: Icons.speed,
                          onTap: () => _speedSheet(context),
                          label: StreamBuilder<double>(
                            stream: p.speedStream,
                            initialData: p.speed,
                            builder: (c, s) => Text('${s.data ?? 1.0}x'),
                          ),
                        ),
                        _Action(
                          icon: Icons.bedtime_outlined,
                          onTap: () => _sleepSheet(context),
                          label: const _SleepLabel(),
                        ),
                        _Action(
                          icon: Icons.queue_music,
                          onTap: () => showQueueSheet(context),
                          label: const Text('Queue'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final Widget label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon),
            const SizedBox(height: 4),
            DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.labelMedium,
              child: label,
            ),
          ],
        ),
      ),
    );
  }
}

class _SleepLabel extends StatelessWidget {
  const _SleepLabel();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: Stream<int>.periodic(const Duration(seconds: 1), (i) => i),
      builder: (c, _) {
        final end = PlayerService.instance.sleepEnd;
        if (end == null) return const Text('Sleep');
        final left = end.difference(DateTime.now());
        if (left.isNegative) return const Text('Sleep');
        return Text(fmtDuration(left));
      },
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar();

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final p = PlayerService.instance.player;
    return StreamBuilder<Duration>(
      stream: p.positionStream,
      builder: (context, snap) {
        final pos = snap.data ?? Duration.zero;
        final dur = p.duration ?? Duration.zero;
        final max =
            dur.inMilliseconds > 0 ? dur.inMilliseconds.toDouble() : 1.0;
        final value = (_drag ?? pos.inMilliseconds.toDouble())
            .clamp(0.0, max)
            .toDouble();
        final shown = Duration(milliseconds: value.round());

        return Column(
          children: [
            Slider(
              min: 0,
              max: max,
              value: value,
              onChanged: (v) => setState(() => _drag = v),
              onChangeEnd: (v) {
                p.seek(Duration(milliseconds: v.round()));
                setState(() => _drag = null);
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [Text(fmtDuration(shown)), Text(fmtDuration(dur))],
              ),
            ),
          ],
        );
      },
    );
  }
}
