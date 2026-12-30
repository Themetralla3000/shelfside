import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';

// A sliver, so search results can be listed below it
class AlbumGrid extends StatelessWidget {
  const AlbumGrid({super.key, required this.albums, required this.onTap});

  final List<Album> albums;
  final void Function(Album album) onTap;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200,
          mainAxisExtent: 250,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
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
    return Pressable(
      onPressed: onTap,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Expanded(
            child: Center(
              child: ClipRRect(
                borderRadius: AppSizes.radius,
                child: cover == null
                    ? const Icon(LucideIcons.disc3, size: 96)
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
            style: AppText.small(context),
          ),
        ],
      ),
    );
  }
}
