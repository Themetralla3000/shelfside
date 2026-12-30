import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/saved_playlist.dart';
import '../service/player-service.dart';
import '../service/playlist-service.dart';
import 'playlist_dialogs.dart';
import 'reorderable_track_list.dart';
import 'kit/button.dart';
import 'kit/page.dart';

class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key, required this.playlist});

  final SavedPlaylist playlist;

  @override
  Widget build(BuildContext context) {
    final service = PlaylistService.instance;
    final player = PlayerService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final tracks = playlist.tracks;
        return SubPage(
          title: playlist.name,
          actions: [
            AppIconButton(
              icon: LucideIcons.play,
              label: 'Play',
              onPressed: tracks.isEmpty
                  ? null
                  : () => player.playTracks(tracks),
            ),
            AppIconButton(
              icon: LucideIcons.shuffle,
              label: 'Shuffle',
              onPressed: tracks.isEmpty
                  ? null
                  : () => player.playTracks(tracks, shuffle: true),
            ),
            AppIconButton(
              icon: LucideIcons.trash2,
              label: 'Delete',
              onPressed: () async {
                if (!await confirmDeletePlaylist(context, playlist.name)) {
                  return;
                }
                service.delete(playlist);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
          child: ReorderableTrackList(
            tracks: tracks,
            onTap: (i) => player.playTracks(tracks, index: i),
            onMove: (from, to) => service.move(playlist, from, to),
            onRemove: (i) => service.remove(playlist, i),
          ),
        );
      },
    );
  }
}
