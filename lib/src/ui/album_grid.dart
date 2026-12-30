import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../domain/album.dart';

// A sliver, so search results can be listed below it
class AlbumGrid extends StatelessWidget {
  const AlbumGrid({super.key, required this.albums, required this.onTap});

  final List<Album> albums;
  final void Function(Album album) onTap;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(24),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 240,
          crossAxisSpacing: 20,
          mainAxisSpacing: 20,
        ),
        itemCount: albums.length,
        itemBuilder: (context, i) =>
            _AlbumTile(album: albums[i], onTap: () => onTap(albums[i])),
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.album, required this.onTap});

  final Album album;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cover = album.coverPath;
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: cover == null
                    ? const Icon(Icons.album, size: 96)
                    : Image.file(File(cover), cacheWidth: 400),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(album.title, maxLines: 1, overflow: .ellipsis),
          Text(
            album.artist,
            maxLines: 1,
            overflow: .ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
