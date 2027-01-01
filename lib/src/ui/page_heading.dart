import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/track.dart';
import '../service/player-service.dart';
import 'format.dart';
import 'kit/button.dart';
import 'kit/theme.dart';

// The title of an album or playlist with its play buttons, as tall as the cover at its
// side
class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.title,
    this.details = const [],
    required this.tracks,
    this.actions = const [],
  });

  final String title;
  final List<Object> details; // Shown before the number of tracks
  final List<Track> tracks;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return Container(
      constraints: BoxConstraints(
        minHeight: AppSizes.isNarrow(context) ? 0 : AppSizes.cover,
      ),
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisAlignment: .end,
        crossAxisAlignment: .start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(title, style: AppText.titleIn(context)),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              [...details, formatTracks(tracks)].join(' · '),
              style: const TextStyle(color: AppColors.muted),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                icon: LucideIcons.play,
                label: 'Play',
                onPressed: tracks.isEmpty
                    ? null
                    : () => player.playTracks(tracks),
              ),
              AppButton(
                icon: LucideIcons.shuffle,
                label: 'Shuffle',
                onPressed: tracks.isEmpty
                    ? null
                    : () => player.playTracks(tracks, shuffle: true),
              ),
              ...actions,
            ],
          ),
        ],
      ),
    );
  }
}
