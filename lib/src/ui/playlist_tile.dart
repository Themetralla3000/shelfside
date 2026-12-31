import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/saved_playlist.dart';
import 'format.dart';
import 'kit/page.dart';
import 'kit/theme.dart';
import 'playlist_dialogs.dart';
import 'playlist_page.dart';
import 'tile_grid.dart';

class PlaylistTile extends StatelessWidget {
  const PlaylistTile(this.playlist, {super.key});

  final SavedPlaylist playlist;

  @override
  Widget build(BuildContext context) => Tile(
    image: PlaylistCover(playlist),
    title: playlist.name,
    subtitle: formatTracks(playlist.tracks),
    onTap: () => Navigator.push(
      context,
      pageRoute<void>(PlaylistPage(playlist: playlist)),
    ),
  );
}

class NewPlaylistTile extends StatelessWidget {
  const NewPlaylistTile({super.key});

  @override
  Widget build(BuildContext context) => Tile(
    image: AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.highlight, width: 2),
          borderRadius: AppSizes.radius,
        ),
        child: const Icon(LucideIcons.plus, color: AppColors.muted),
      ),
    ),
    title: 'New playlist',
    onTap: () => showCreatePlaylist(context),
  );
}

// The covers of its first four albums, or just one if there are fewer
class PlaylistCover extends StatelessWidget {
  const PlaylistCover(this.playlist, {super.key});

  final SavedPlaylist playlist;

  @override
  Widget build(BuildContext context) {
    final covers = {for (final track in playlist.tracks) ?track.coverPath};
    final columns = covers.length < 4 ? 1 : 2;
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        clipBehavior: .antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppSizes.radius,
        ),
        child: covers.isEmpty
            ? const Icon(LucideIcons.listMusic, size: 48)
            : GridView.count(
                crossAxisCount: columns,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final cover in covers.take(columns * columns))
                    Image.file(
                      File(cover),
                      cacheWidth: 480 ~/ columns,
                      fit: .cover,
                    ),
                ],
              ),
      ),
    );
  }
}
