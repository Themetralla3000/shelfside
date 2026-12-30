import 'package:material_ui/material_ui.dart';

import '../service/player-service.dart';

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
            const SizedBox(width: 16),
            SizedBox(
              width: 220,
              child: StreamBuilder(
                stream: player.currentTrack,
                builder: (context, snapshot) => Column(
                  mainAxisSize: .min,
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
            ),
            const Expanded(child: _SeekBar()),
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
              Text(_format(Duration(milliseconds: value.round()))),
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
              Text(_format(duration)),
            ],
          );
        },
      ),
    );
  }

  String _format(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}
