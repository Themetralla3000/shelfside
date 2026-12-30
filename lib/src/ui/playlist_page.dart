import 'package:material_ui/material_ui.dart';

import '../domain/saved_playlist.dart';
import '../service/player-service.dart';
import '../service/playlist-service.dart';
import 'playlist_dialogs.dart';
import 'reorderable_track_list.dart';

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
        return Scaffold(
          appBar: AppBar(
            title: Text(playlist.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.play_arrow),
                onPressed: tracks.isEmpty
                    ? null
                    : () => player.playTracks(tracks),
              ),
              IconButton(
                icon: const Icon(Icons.shuffle),
                onPressed: tracks.isEmpty
                    ? null
                    : () => player.playTracks(tracks, shuffle: true),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  if (!await confirmDeletePlaylist(context, playlist.name)) {
                    return;
                  }
                  service.delete(playlist);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
          body: ReorderableTrackList(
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
