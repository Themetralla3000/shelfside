import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/saved_playlist.dart';
import '../domain/track.dart';
import '../service/playlist-service.dart';
import 'kit/button.dart';
import 'kit/dialog.dart';
import 'kit/list_row.dart';
import 'kit/text_input.dart';

// Asks for a name and creates the playlist. Null if cancelled
Future<SavedPlaylist?> showCreatePlaylist(BuildContext context) async {
  final name = await showAppDialog<String>(
    context,
    title: 'New playlist',
    children: (context) => [
      TextInput(
        placeholder: 'Name, then press Enter',
        autofocus: true,
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
    ],
  );
  if (name == null || name.trim().isEmpty) return null;
  return PlaylistService.instance.create(name);
}

Future<void> showAddToPlaylist(BuildContext context, Track track) {
  final service = PlaylistService.instance;
  return showAppDialog<void>(
    context,
    title: 'Add to playlist',
    children: (context) => [
      for (final playlist in service.playlists)
        ListRow(
          title: playlist.name,
          onTap: () {
            service.add(playlist, track);
            Navigator.pop(context);
          },
        ),
      ListRow(
        leading: const Icon(LucideIcons.plus),
        title: 'New playlist',
        onTap: () async {
          final playlist = await showCreatePlaylist(context);
          if (playlist == null) return;
          service.add(playlist, track);
          if (context.mounted) Navigator.pop(context);
        },
      ),
    ],
  );
}

Future<bool> confirmDeletePlaylist(BuildContext context, String name) async =>
    await showAppDialog<bool>(
      context,
      title: 'Delete "$name"?',
      children: (context) => [
        Row(
          mainAxisAlignment: .end,
          children: [
            AppButton(
              label: 'Cancel',
              onPressed: () => Navigator.pop(context, false),
            ),
            AppButton(
              label: 'Delete',
              onPressed: () => Navigator.pop(context, true),
            ),
          ],
        ),
      ],
    ) ??
    false;
