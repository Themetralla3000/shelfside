import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'album_editor.dart';
import 'disc_case.dart';
import 'kit/button.dart';
import 'kit/page.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'page_heading.dart';
import 'scan_viewer.dart';
import 'track_row.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return SubPage(
      child: StreamBuilder(
        stream: player.currentTrack,
        initialData: player.current,
        builder: (context, snapshot) {
          final current = snapshot.data;
          final narrow = AppSizes.isNarrow(context);
          final side = Column(
            crossAxisAlignment: .start,
            spacing: 20,
            children: [
              DiscCase(
                key: DiscCase.keyOf(album),
                album: album,
                // While it plays, the disc is in the player bar
                empty:
                    current != null &&
                    LibraryService.instance.albumOf(current)?.path ==
                        album.path,
              ),
              Row(
                spacing: 12,
                children: [
                  if (album.backPath case final back?)
                    _Scan(album: album, label: 'Back', path: back),
                  if (album.booklet.firstOrNull case final page?)
                    _Scan(album: album, label: 'Booklet', path: page),
                ],
              ),
            ],
          );
          return Stack(
            children: [
              ListView(
                padding: narrow
                    ? const EdgeInsets.fromLTRB(12, 8, 12, AppSizes.overhang)
                    : const EdgeInsets.fromLTRB(354, 8, 24, 24),
                children: [
                  if (narrow)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 0, 20),
                      child: side,
                    ),
                  PageHeading(
                    title: album.title,
                    details: [album.artist, ?album.year],
                    tracks: album.tracks,
                    // The edit is saved in the folder, so it must have its own
                    actions: [
                      if (Directory(album.path).existsSync()) ...[
                        AppButton(
                          icon: LucideIcons.pencil,
                          label: 'Edit',
                          onPressed: () => editAlbum(context, album),
                        ),
                        // The same page, which looks for it when it opens
                        if (album.coverPath == null ||
                            album.booklet.isEmpty ||
                            album.tracks.first.discPath == null)
                          AppButton(
                            icon: LucideIcons.imageDown,
                            label: 'Find artwork',
                            onPressed: () => editAlbum(context, album),
                          ),
                      ],
                    ],
                  ),
                  for (final (i, track) in album.tracks.indexed)
                    TrackRow(
                      divider: i > 0,
                      track: track,
                      selected: track.path == current?.path,
                      leading: Text('${track.number}', style: AppText.small),
                      onTap: () => player.playTracks(album.tracks, index: i),
                    ),
                ],
              ),
              // Stays in place while the tracks scroll
              if (!narrow) Positioned(left: 24, top: 8, child: side),
            ],
          );
        },
      ),
    );
  }
}

class _Scan extends StatelessWidget {
  const _Scan({required this.album, required this.label, required this.path});

  final Album album;
  final String label, path;

  @override
  Widget build(BuildContext context) {
    return Pressable.builder(
      onPressed: () =>
          Navigator.of(context)
              .push(pageRoute<void>(ScanViewer(album: album, initial: path))),
      builder: (active) => Column(
        crossAxisAlignment: .start,
        spacing: 6,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            transform: Matrix4.translationValues(0, active ? -4 : 0, 0),
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color(0x59000000),
                  offset: Offset(0, 2),
                  blurRadius: 8,
                ),
              ],
            ),
            child: Image.file(
              File(path),
              width: 114,
              height: 88,
              cacheWidth: 400,
              fit: .cover,
            ),
          ),
          Text(
            label,
            style: AppText.small.copyWith(
              color: active ? AppColors.text : null,
            ),
          ),
        ],
      ),
    );
  }
}
