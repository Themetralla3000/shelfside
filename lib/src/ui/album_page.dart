import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'disc_case.dart';
import 'kit/button.dart';
import 'kit/page.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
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
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(354, 8, 24, 24),
                children: [
                  _Heading(album: album),
                  const SizedBox(height: 16),
                  for (final (i, track) in album.tracks.indexed)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : Border(
                                top: BorderSide(
                                  color: AppColors.of(context).highlight,
                                ),
                              ),
                      ),
                      child: TrackRow(
                        track: track,
                        selected: track.path == current?.path,
                        leading: Text(
                          '${track.number}',
                          style: AppText.small(context),
                        ),
                        onTap: () => player.playTracks(album.tracks, index: i),
                      ),
                    ),
                ],
              ),
              // Stays in place while the tracks scroll
              Positioned(
                left: 24,
                top: 8,
                child: Column(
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
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final length = album.tracks.fold(Duration.zero, (d, t) => d + t.duration);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: DiscCase.size),
      child: Column(
        mainAxisAlignment: .end,
        crossAxisAlignment: .start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(album.title, style: AppText.title),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              [
                album.artist,
                ?album.year,
                '${album.tracks.length} tracks',
                '${(length.inSeconds / 60).round()} min',
              ].join(' · '),
              style: TextStyle(color: AppColors.of(context).muted),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                icon: LucideIcons.play,
                label: 'Play',
                onPressed: () => player.playTracks(album.tracks),
              ),
              AppButton(
                icon: LucideIcons.shuffle,
                label: 'Shuffle',
                onPressed: () => player.playTracks(album.tracks, shuffle: true),
              ),
            ],
          ),
        ],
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
            style: AppText.small(context)
                .copyWith(color: active ? AppColors.text : null),
          ),
        ],
      ),
    );
  }
}
