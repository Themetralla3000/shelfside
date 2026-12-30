import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../domain/album.dart';
import '../service/player-service.dart';
import '../service/queue-service.dart';
import 'format.dart';
import 'playlist_dialogs.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final cover = album.coverPath;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 200,
                child: cover == null
                    ? const Icon(Icons.album, size: 96)
                    : Image.file(File(cover), cacheWidth: 400),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      album.title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text([album.artist, ?album.year].join(' · ')),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        FilledButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Play'),
                          onPressed: () => player.playTracks(album.tracks),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.shuffle),
                          label: const Text('Shuffle'),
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
            ListTile(
              leading: Text('${track.number}'),
              title: Text(track.title),
              trailing: Row(
                mainAxisSize: .min,
                children: [
                  Text(formatDuration(track.duration)),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.queue_music),
                    tooltip: 'Add to queue',
                    onPressed: () => QueueService.instance.append(track),
                  ),
                  IconButton(
                    icon: const Icon(Icons.playlist_add),
                    tooltip: 'Add to playlist',
                    onPressed: () => showAddToPlaylist(context, track),
                  ),
                ],
              ),
              onTap: () => player.playTracks(album.tracks, index: i),
            ),
        ],
      ),
    );
  }
}
