import 'package:material_ui/material_ui.dart';

import '../domain/track.dart';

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
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      itemCount: tracks.length,
      onReorderItem: onMove,
      itemBuilder: (context, i) => ListTile(
        // The same track can be repeated, so its path is not a valid key
        key: ValueKey(i),
        selected: i == current,
        leading: ReorderableDragStartListener(
          index: i,
          child: const Icon(Icons.drag_handle),
        ),
        title: Text(tracks[i].title, maxLines: 1, overflow: .ellipsis),
        subtitle: Text(tracks[i].artist, maxLines: 1, overflow: .ellipsis),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => onRemove(i),
        ),
        onTap: () => onTap(i),
      ),
    );
  }
}
