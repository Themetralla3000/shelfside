import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/track.dart';
import 'kit/button.dart';
import 'kit/list_row.dart';
import 'kit/theme.dart';

// Editable track list, shared by the queue and the playlists
class ReorderableTrackList extends StatelessWidget {
  const ReorderableTrackList({
    super.key,
    required this.tracks,
    this.current,
    required this.onTap,
    required this.onMove,
    required this.onRemove,
  });

  final List<Track> tracks;
  final int? current;
  final void Function(int index) onTap;
  final void Function(int from, int to) onMove;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return ReorderableList(
      padding: const EdgeInsets.only(bottom: AppSizes.overhang),
      itemCount: tracks.length,
      onReorderItem: onMove,
      itemBuilder: (context, i) => ListRow(
        // The same track can be repeated, so its path is not a valid key
        key: ValueKey(i),
        selected: i == current,
        leading: ReorderableDragStartListener(
          index: i,
          child: const Icon(LucideIcons.gripVertical),
        ),
        title: tracks[i].title,
        subtitle: tracks[i].artist,
        trailing: AppIconButton(
          icon: LucideIcons.x,
          label: 'Remove',
          onPressed: () => onRemove(i),
        ),
        onTap: () => onTap(i),
      ),
    );
  }
}
