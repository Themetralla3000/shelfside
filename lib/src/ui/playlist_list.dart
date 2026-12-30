import 'package:material_ui/material_ui.dart';

import '../service/playlist-service.dart';
import 'playlist_dialogs.dart';
import 'playlist_page.dart';

class PlaylistList extends StatelessWidget {
  const PlaylistList({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PlaylistService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('New playlist'),
            onTap: () => showCreatePlaylist(context),
          ),
          for (final playlist in service.playlists)
            ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(playlist.name),
              subtitle: Text('${playlist.tracks.length} tracks'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PlaylistPage(playlist: playlist),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
