import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import '../domain/saved_playlist.dart';
import '../domain/track.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import '../service/playlist-service.dart';
import 'kit/button.dart';
import 'kit/page.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'page_heading.dart';
import 'playlist_dialogs.dart';
import 'playlist_tile.dart';
import 'track_row.dart';

class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key, required this.playlist});

  final SavedPlaylist playlist;

  Future<void> _delete(BuildContext context) async {
    if (!await confirmDeletePlaylist(context, playlist.name)) return;
    PlaylistService.instance.delete(playlist);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final service = PlaylistService.instance;
    final player = PlayerService.instance;
    return SubPage(
      child: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final tracks = playlist.tracks;
          final narrow = AppSizes.isNarrow(context);
          final left = narrow ? 12.0 : 354.0, right = narrow ? 12.0 : 24.0;
          final side = Column(
            crossAxisAlignment: .start,
            spacing: 20,
            children: [
              PlaylistCover(playlist),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  // As many as fit above the player bar
                  for (final album in {
                    for (final track in tracks)
                      ?LibraryService.instance.albumOf(track),
                  }.take(12))
                    if (album.coverPath case final cover?)
                      _AlbumLink(album: album, cover: cover),
                ],
              ),
            ],
          );
          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  if (narrow)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                      sliver: SliverToBoxAdapter(
                        child: Align(
                          alignment: .centerLeft,
                          child: SizedBox(width: AppSizes.cover, child: side),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(left, 8, right, 0),
                    sliver: SliverToBoxAdapter(
                      child: PageHeading(
                        title: playlist.name,
                        tracks: tracks,
                        actions: [
                          AppButton(
                            icon: LucideIcons.trash2,
                            label: 'Delete',
                            onPressed: () => _delete(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      left,
                      0,
                      right,
                      AppSizes.overhang,
                    ),
                    sliver: StreamBuilder(
                      stream: player.currentTrack,
                      initialData: player.current,
                      builder: (context, snapshot) => SliverReorderableList(
                        itemCount: tracks.length,
                        onReorderItem: (from, to) =>
                            service.move(playlist, from, to),
                        itemBuilder: (context, i) => TrackRow(
                          // The same track can be repeated
                          key: ValueKey(i),
                          track: tracks[i],
                          divider: i > 0,
                          selected: tracks[i].path == snapshot.data?.path,
                          leading: _Leading(number: i + 1, track: tracks[i]),
                          subtitle: tracks[i].artist,
                          actions: [
                            ReorderableDragStartListener(
                              index: i,
                              child: const MouseRegion(
                                cursor: SystemMouseCursors.grab,
                                child: Padding(
                                  padding: EdgeInsets.all(10),
                                  child: Icon(LucideIcons.gripVertical),
                                ),
                              ),
                            ),
                            AppIconButton(
                              icon: LucideIcons.x,
                              label: 'Remove',
                              onPressed: () => service.remove(playlist, i),
                            ),
                          ],
                          onTap: () => player.playTracks(tracks, index: i),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              // Stays in place while the tracks scroll
              if (!narrow)
                Positioned(
                  left: 24,
                  top: 8,
                  width: AppSizes.cover,
                  child: side,
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Leading extends StatelessWidget {
  const _Leading({required this.number, required this.track});

  final int number;
  final Track track;

  @override
  Widget build(BuildContext context) {
    final cover = track.coverPath;
    return Row(
      spacing: 12,
      children: [
        SizedBox(width: 24, child: Text('$number', style: AppText.small)),
        ClipRRect(
          borderRadius: AppSizes.radius,
          child: SizedBox.square(
            dimension: 40,
            child: cover == null
                ? const Icon(LucideIcons.music)
                : Image.file(File(cover), cacheWidth: 80, fit: .cover),
          ),
        ),
      ],
    );
  }
}

class _AlbumLink extends StatelessWidget {
  const _AlbumLink({required this.album, required this.cover});

  final Album album;
  final String cover;

  @override
  Widget build(BuildContext context) => Pressable.builder(
    label: album.title,
    onPressed: () => openAlbum(album),
    builder: (active) => AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      transform: Matrix4.translationValues(0, active ? -3 : 0, 0),
      child: ClipRRect(
        borderRadius: AppSizes.radius,
        child: Image.file(
          File(cover),
          width: 54,
          height: 54,
          cacheWidth: 108,
          fit: .cover,
        ),
      ),
    ),
  );
}
