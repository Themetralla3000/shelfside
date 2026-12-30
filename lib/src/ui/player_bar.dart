import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/loop_mode.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'disc.dart';
import 'format.dart';
import 'kit/button.dart';
import 'kit/pressable.dart';
import 'kit/slider.dart';
import 'kit/theme.dart';
import 'navigation.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key, required this.onQueue});

  final VoidCallback onQueue;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return Container(
      height: 72,
      color: AppColors.of(context).surface,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          AppIconButton(
            icon: LucideIcons.skipBack,
            label: 'Previous',
            onPressed: player.previous,
          ),
          StreamBuilder(
            stream: player.playing,
            initialData: player.isPlaying,
            builder: (context, snapshot) {
              final playing = snapshot.data!;
              return AppIconButton(
                icon: playing ? LucideIcons.pause : LucideIcons.play,
                label: playing ? 'Pause' : 'Play',
                onPressed: player.playOrPause,
              );
            },
          ),
          AppIconButton(
            icon: LucideIcons.skipForward,
            label: 'Next',
            onPressed: player.next,
          ),
          StreamBuilder(
            stream: player.loopModeChanges,
            initialData: player.loopMode,
            builder: (context, snapshot) {
              final mode = snapshot.data!;
              return AppIconButton(
                icon: mode == .one ? LucideIcons.repeat1 : LucideIcons.repeat,
                label: 'Loop: ${mode.name}',
                color: mode == .off
                    ? AppColors.of(context).muted
                    : AppColors.text,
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
            initialData: player.current,
            builder: (context, snapshot) {
              final track = snapshot.data;
              final album = track == null
                  ? null
                  : LibraryService.instance.albumOf(track);
              return Pressable(
                onPressed: album == null ? null : () => openAlbum(album),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    if (track != null) ...[
                      StreamBuilder(
                        stream: player.playing,
                        initialData: player.isPlaying,
                        builder: (context, snapshot) => Disc(
                          imagePath: track.discPath,
                          size: 56,
                          spinning: snapshot.data!,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    SizedBox(
                      width: 220,
                      child: Column(
                        mainAxisAlignment: .center,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            track?.title ?? '',
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                          Text(
                            track?.artist ?? '',
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: AppText.small(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          const Expanded(child: _SeekBar()),
          const SizedBox(width: 24),
          const Icon(LucideIcons.volume2),
          const SizedBox(width: 12),
          SizedBox(
            width: 96,
            child: StreamBuilder(
              stream: player.volumeChanges,
              initialData: player.volume,
              builder: (context, snapshot) => AppSlider(
                label: 'Volume',
                max: 100,
                value: snapshot.data!,
                onChanged: player.setVolume,
              ),
            ),
          ),
          const SizedBox(width: 12),
          AppIconButton(
            icon: LucideIcons.listMusic,
            label: 'Queue',
            onPressed: onQueue,
          ),
        ],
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

  // Slider value while dragging, so playback updates don't move it
  double? _dragging;

  Future<void> _seek() async {
    final target = _dragging;
    if (target == null) return;
    await _player.seek(Duration(milliseconds: target.round()));
    if (mounted) setState(() => _dragging = null);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _player.duration,
      initialData: _player.currentDuration,
      builder: (context, durationSnapshot) => StreamBuilder(
        stream: _player.position,
        initialData: _player.currentPosition,
        builder: (context, positionSnapshot) {
          final duration = durationSnapshot.data!;
          final position = positionSnapshot.data!;
          final value = _dragging ?? position.inMilliseconds.toDouble();
          return Row(
            spacing: 12,
            children: [
              Text(
                formatDuration(Duration(milliseconds: value.round())),
                style: AppText.small(context),
              ),
              Expanded(
                child: AppSlider(
                  label: 'Position',
                  max: duration.inMilliseconds.toDouble(),
                  value: value,
                  onChanged: (v) => setState(() => _dragging = v),
                  onChangeEnd: _seek,
                ),
              ),
              Text(formatDuration(duration), style: AppText.small(context)),
            ],
          );
        },
      ),
    );
  }
}
