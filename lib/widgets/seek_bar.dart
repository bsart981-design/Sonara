import 'package:flutter/material.dart';

import '../core/helpers/format_helpers.dart';

class SeekBar extends StatefulWidget {
  final Stream<Duration> positionStream;
  final Duration total;
  final ValueChanged<Duration> onSeek;

  const SeekBar({
    super.key,
    required this.positionStream,
    required this.total,
    required this.onSeek,
  });

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  double? _drag;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Duration>(
      stream: widget.positionStream,
      builder: (context, snap) {
        final totalMs = widget.total.inMilliseconds;
        final posMs = (snap.data ?? Duration.zero).inMilliseconds;
        final maxV = totalMs > 0 ? totalMs.toDouble() : 1.0;
        final cur = (_drag ?? posMs.toDouble()).clamp(0.0, maxV).toDouble();
        final style = TextStyle(
          fontSize: 12,
          color:
              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
        );
        // Progress always runs left to right, like every music player.
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Slider(
                value: cur,
                min: 0,
                max: maxV,
                onChangeStart:
                    totalMs > 0 ? (v) => setState(() => _drag = v) : null,
                onChanged:
                    totalMs > 0 ? (v) => setState(() => _drag = v) : null,
                onChangeEnd: totalMs > 0
                    ? (v) {
                        widget.onSeek(Duration(milliseconds: v.round()));
                        setState(() => _drag = null);
                      }
                    : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(fmtDuration(Duration(milliseconds: cur.round())),
                        style: style),
                    Text(fmtDuration(widget.total), style: style),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
