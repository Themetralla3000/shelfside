import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/playlist-service.dart';
import 'playlist_dialogs.dart';
import 'playlist_page.dart';
import 'kit/list_row.dart';
import 'kit/page.dart';
import 'kit/theme.dart';

class PlaylistList extends StatelessWidget {
  const PlaylistList({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PlaylistService.instance;
    return ListenableBuilder(
      listenable: service,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.only(bottom: AppSizes.overhang),
        children: [
          ListRow(
            leading: const Icon(LucideIcons.plus),
            title: 'New playlist',
            onTap: () => showCreatePlaylist(context),
          ),
          for (final playlist in service.playlists)
            ListRow(
              leading: const Icon(LucideIcons.listMusic),
              title: playlist.name,
              subtitle: '${playlist.tracks.length} tracks',
              onTap: () =>
                  Navigator.of(context)
                      .push(pageRoute<void>(PlaylistPage(playlist: playlist))),
            ),
        ],
      ),
    );
  }
}
