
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
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
          ),
          child: child,
        );
      },
    ),
  );
}

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  void _togglePlay(PlayerState? state) {
    final player = PlayerService.instance.player;

    final completed =
        state?.processingState == ProcessingState.completed;

    if (completed) {
      player.seek(Duration.zero, index: 0);
      player.play();
    } else if (state?.playing ?? false) {
      player.pause();
    } else {
      player.play();
    }
  }

  void _speedSheet(BuildContext context) {
    final player = PlayerService.instance.player;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Playback speed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                StreamBuilder<double>(
                  stream: player.speedStream,
                  initialData: player.speed,
                  builder: (context, snapshot) {
                    final currentSpeed = snapshot.data ?? 1.0;

                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        0.5,
                        0.75,
                        1.0,
                        1.25,
                        1.5,
                        1.75,
                        2.0,
                      ].map((speed) {
                        return ChoiceChip(
                          label: Text('${speed}x'),
                          selected: currentSpeed == speed,
                          onSelected: (_) {
                            player.setSpeed(speed);
                          },
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _sleepSheet(BuildContext context) {
    final service = PlayerService.instance;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: Text(
                    'Sleep timer',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                for (final minutes in [10, 15, 30, 45, 60, 90])
                  ListTile(
                    leading: const Icon(Icons.bedtime_outlined),
                    title: Text('$minutes minutes'),
                    onTap: () {
                      service.setSleepTimer(
                        Duration(minutes: minutes),
                      );

                      Navigator.pop(ctx);

                      snack(
                        context,
                        'Music will stop in $minutes minutes',
                      );
                    },
                  ),
                if (service.sleepEnd != null)
                  ListTile(
                    leading: const Icon(Icons.timer_off_outlined),
                    title: const Text('Turn off timer'),
                    onTap: () {
                      service.setSleepTimer(null);
                      Navigator.pop(ctx);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = PlayerService.instance;
    final player = service.player;
    final colors = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final song = service.currentSong;

        if (song == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Text('Nothing playing'),
            ),
          );
        }

        final favorite = context.select<UserDataProvider, bool>(
          (userData) => userData.isFavorite(song.id),
        );

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.primaryContainer,
                  colors.surface,
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    // Top navigation
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            size: 32,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Now Playing',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.equalizer),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const EqualizerScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    // Album cover
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double artSize = math.min(
                            math.min(
                              constraints.maxWidth,
                              constraints.maxHeight - 16,
                            ),
                            380.0,
                          ).toDouble();

                          return Center(
                            child: CoverArt(
                              id: song.id,
                              size: artSize < 120 ? 120.0 : artSize,
                              radius: 28,
                              hq: true,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Song information
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                song.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                artistName(song.artist),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          iconSize: 30,
                          icon: Icon(
                            favorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: favorite
                                ? Colors.redAccent
                                : null,
                          ),
                          onPressed: () {
                            context
                                .read<UserDataProvider>()
                                .toggleFavorite(song.id);
                          },
                        ),
                      ],
                    ),

                    // Seek bar
                    const _SeekBar(),

                    // Playback controls
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        StreamBuilder<bool>(
                          stream: player.shuffleModeEnabledStream,
                          builder: (context, snapshot) {
                            final enabled = snapshot.data ?? false;

                            return IconButton(
                              icon: Icon(
                                Icons.shuffle,
                                color: enabled ? colors.primary : null,
                              ),
                              onPressed: service.toggleShuffle,
                            );
                          },
                        ),

                        IconButton(
                          iconSize: 42,
                          icon: const Icon(Icons.skip_previous),
                          onPressed: player.seekToPrevious,
                        ),

                        StreamBuilder<PlayerState>(
                          stream: player.playerStateStream,
                          builder: (context, snapshot) {
                            final state = snapshot.data;

                            final busy =
                                state?.processingState ==
                                    ProcessingState.loading ||
                                state?.processingState ==
                                    ProcessingState.buffering;

                            final completed =
                                state?.processingState ==
                                    ProcessingState.completed;

                            final showPause =
                                (state?.playing ?? false) &&
                                !completed;

                            return SizedBox(
                              width: 76,
                              height: 76,
                              child: busy
                                  ? const Padding(
                                      padding: EdgeInsets.all(22),
                                      child:
                                          CircularProgressIndicator(),
                                    )
                                  : IconButton.filled(
                                      iconSize: 42,
                                      icon: Icon(
                                        showPause
                                            ? Icons.pause
                                            : Icons.play_arrow,
                                      ),
                                      onPressed: () {
                                        _togglePlay(state);
                                      },
                                    ),
                            );
                          },
                        ),

                        IconButton(
                          iconSize: 42,
                          icon: const Icon(Icons.skip_next),
                          onPressed: player.seekToNext,
                        ),

                        StreamBuilder<LoopMode>(
                          stream: player.loopModeStream,
                          builder: (context, snapshot) {
                            final mode =
                                snapshot.data ?? LoopMode.off;

                            return IconButton(
                              icon: Icon(
                                mode == LoopMode.one
                                    ? Icons.repeat_one
                                    : Icons.repeat,
                                color: mode == LoopMode.off
                                    ? null
                                    : colors.primary,
                              ),
                              onPressed: service.cycleLoopMode,
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Extra actions
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceEvenly,
                      children: [
                        _Action(
                          icon: Icons.speed,
                          onTap: () => _speedSheet(context),
                          label: StreamBuilder<double>(
                            stream: player.speedStream,
                            initialData: player.speed,
                            builder: (context, snapshot) {
                              return Text(
                                '${snapshot.data ?? 1.0}x',
                              );
                            },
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

// Action button
class _Action extends StatelessWidget {
  const _Action({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Widget label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 8,
        ),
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

// Sleep timer label
class _SleepLabel extends StatelessWidget {
  const _SleepLabel();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: Stream<int>.periodic(
        const Duration(seconds: 1),
        (index) => index,
      ),
      builder: (context, snapshot) {
        final end = PlayerService.instance.sleepEnd;

        if (end == null) {
          return const Text('Sleep');
        }

        final remaining = end.difference(DateTime.now());

        if (remaining.isNegative) {
          return const Text('Sleep');
        }

        return Text(fmtDuration(remaining));
      },
    );
  }
}

// Music seek bar
class _SeekBar extends StatefulWidget {
  const _SeekBar();

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance.player;

    return StreamBuilder<Duration>(
      stream: player.positionStream,
      builder: (context, snapshot) {
        final position = snapshot.data ?? Duration.zero;
        final duration = player.duration ?? Duration.zero;

        final double maxValue =
            duration.inMilliseconds > 0
                ? duration.inMilliseconds.toDouble()
                : 1.0;

        final double value = (_drag ??
                position.inMilliseconds.toDouble())
            .clamp(0.0, maxValue)
            .toDouble();

        final shown = Duration(
          milliseconds: value.round(),
        );

        return Column(
          children: [
            Slider(
              min: 0,
              max: maxValue,
              value: value,
              onChanged: (newValue) {
                setState(() {
                  _drag = newValue;
                });
              },
              onChangeEnd: (newValue) {
                player.seek(
                  Duration(
                    milliseconds: newValue.round(),
                  ),
                );

                setState(() {
                  _drag = null;
                });
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
              ),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(fmtDuration(shown)),
                  Text(fmtDuration(duration)),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
