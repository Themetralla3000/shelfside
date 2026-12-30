import 'package:material_ui/material_ui.dart';

import '../domain/saved_playlist.dart';
import '../domain/track.dart';
import '../service/playlist-service.dart';

// Asks for a name and creates the playlist. Null if cancelled
Future<SavedPlaylist?> showCreatePlaylist(BuildContext context) async {
  final name = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('New playlist'),
      content: TextField(
        autofocus: true,
        decoration: const InputDecoration(hintText: 'Name, then press Enter'),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
    ),
  );
  if (name == null || name.trim().isEmpty) return null;
  return PlaylistService.instance.create(name);
}

Future<void> showAddToPlaylist(BuildContext context, Track track) async {
  final service = PlaylistService.instance;
  await showDialog<void>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Add to playlist'),
      children: [
        for (final playlist in service.playlists)
          SimpleDialogOption(
            child: Text(playlist.name),
            onPressed: () {
              service.add(playlist, track);
              Navigator.pop(context);
            },
          ),
        SimpleDialogOption(
          child: const Text('+ New playlist'),
          onPressed: () async {
            final playlist = await showCreatePlaylist(context);
            if (playlist == null) return;
            service.add(playlist, track);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    ),
  );
}

Future<bool> confirmDeletePlaylist(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;
