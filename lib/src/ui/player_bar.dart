import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../domain/loop_mode.dart';
import '../service/player-service.dart';
import 'format.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.skip_previous),
              onPressed: player.previous,
            ),
            StreamBuilder(
              stream: player.playing,
              builder: (context, snapshot) => IconButton(
                icon: Icon(
                  snapshot.data ?? false ? Icons.pause : Icons.play_arrow,
                ),
                onPressed: player.playOrPause,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.skip_next),
              onPressed: player.next,
            ),
            StreamBuilder(
              stream: player.loopModeChanges,
              initialData: player.loopMode,
              builder: (context, snapshot) {
                final mode = snapshot.data!;
                return IconButton(
                  icon: Icon(
                    mode == .one ? Icons.repeat_one : Icons.repeat,
                    color: mode == .off
                        ? null
                        : Theme.of(context).colorScheme.primary,
                  ),
                  tooltip: 'Loop: ${mode.name}',
                  // Cycles off, all, one
                  onPressed: () => player.setLoopMode(
                    LoopMode.values[(mode.index + 1) % LoopMode.values.length],
                  ),
                );
              },
            ),
            const SizedBox(width: 16),
            StreamBuilder(
              stream: player.currentTrack,
              builder: (context, snapshot) {
                final cover = snapshot.data?.coverPath;
                return Row(
                  children: [
                    if (cover != null) ...[
                      Image.file(File(cover), width: 56, cacheWidth: 112),
                      const SizedBox(width: 12),
                    ],
                    SizedBox(
                      width: 220,
                      child: Column(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            snapshot.data?.title ?? '',
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                          Text(
                            snapshot.data?.artist ?? '',
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const Expanded(child: _SeekBar()),
            const Icon(Icons.volume_up),
            SizedBox(
              width: 120,
              child: StreamBuilder(
                stream: player.volumeChanges,
                initialData: player.volume,
                builder: (context, snapshot) => Slider(
                  max: 100,
                  value: snapshot.data!.clamp(0, 100),
                  onChanged: player.setVolume,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.queue_music),
              onPressed: Scaffold.of(context).openEndDrawer,
            ),
          ],
        ),
      ),
    );
  }
}

class _SeekBar extends StatefulWidget {
  const _SeekBar();

  @override
  State<_SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<_SeekBar> {
  final _player = PlayerService.instance;

  // Slider value while dragging, so playback updates don't move the thumb
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _player.duration,
      builder: (context, durationSnapshot) => StreamBuilder(
        stream: _player.position,
        builder: (context, positionSnapshot) {
          final duration = durationSnapshot.data ?? Duration.zero;
          final position = positionSnapshot.data ?? Duration.zero;
          final max = duration.inMilliseconds.toDouble();
          final value = _dragging ?? position.inMilliseconds.toDouble();
          return Row(
            children: [
              Text(formatDuration(Duration(milliseconds: value.round()))),
              Expanded(
                child: Slider(
                  max: max,
                  value: value.clamp(0, max),
                  onChanged: max == 0
                      ? null
                      : (v) => setState(() => _dragging = v),
                  onChangeEnd: (v) async {
                    await _player.seek(Duration(milliseconds: v.round()));
                    if (mounted) setState(() => _dragging = null);
                  },
                ),
              ),
              Text(formatDuration(duration)),
            ],
          );
        },
      ),
    );
  }
}
