import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/loop_mode.dart';
import '../service/player-service.dart';
import 'format.dart';
import 'kit/button.dart';
import 'kit/slider.dart';
import 'kit/theme.dart';

// The controls shared by the player bar and its full view
class PlayerButtons extends StatelessWidget {
  const PlayerButtons({super.key, this.circle = 44, this.compact = false});

  final double circle; // Of the play button
  final bool compact; // Only play and next

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return Row(
      mainAxisSize: .min,
      children: [
        if (!compact)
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
              circle: circle,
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
        if (!compact)
          StreamBuilder(
            stream: player.loopModeChanges,
            initialData: player.loopMode,
            builder: (context, snapshot) {
              final mode = snapshot.data!;
              return AppIconButton(
                icon: mode == .one ? LucideIcons.repeat1 : LucideIcons.repeat,
                label: 'Loop: ${mode.name}',
                color: mode == .off ? AppColors.muted : AppColors.text,
                // Cycles off, all, one
                onPressed: () => player.setLoopMode(
                  LoopMode.values[(mode.index + 1) % LoopMode.values.length],
                ),
              );
            },
          ),
      ],
    );
  }
}

class VolumeSlider extends StatelessWidget {
  const VolumeSlider({super.key});

  @override
  Widget build(BuildContext context) {
    // Phones have buttons for it
    if (Platform.isAndroid) return const SizedBox.shrink();
    final player = PlayerService.instance;
    return Row(
      mainAxisSize: .min,
      children: [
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
      ],
    );
  }
}

class SeekBar extends StatefulWidget {
  const SeekBar({super.key});

  @override
  State<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends State<SeekBar> {
  final _player = PlayerService.instance;

  // Every update redraws the window, and the slider moves a few pixels a second
  late final _position = _player.position.distinct(
    (a, b) => a.inMilliseconds ~/ 250 == b.inMilliseconds ~/ 250,
  );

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
        stream: _position,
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
                style: AppText.small,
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
              Text(formatDuration(duration), style: AppText.small),
            ],
          );
        },
      ),
    );
  }
}
