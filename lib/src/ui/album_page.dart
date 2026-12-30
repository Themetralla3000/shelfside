import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import '../service/player-service.dart';
import 'kit/button.dart';
import 'kit/page.dart';
import 'kit/theme.dart';
import 'track_row.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final cover = album.coverPath;
    return SubPage(
      child: StreamBuilder(
        stream: player.currentTrack,
        initialData: player.current,
        builder: (context, snapshot) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 200,
                  child: cover == null
                      ? const Icon(LucideIcons.disc3, size: 96)
                      : Image.file(File(cover), cacheWidth: 400),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Text(album.title, style: AppText.title),
                      Text([album.artist, ?album.year].join(' · ')),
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
                            onPressed: () =>
                                player.playTracks(album.tracks, shuffle: true),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            for (final (i, track) in album.tracks.indexed)
              TrackRow(
                track: track,
                selected: track.path == snapshot.data?.path,
                leading: Text('${track.number}', style: AppText.small(context)),
                onTap: () => player.playTracks(album.tracks, index: i),
              ),
          ],
        ),
      ),
    );
  }
}
