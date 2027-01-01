import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import 'cover.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// A sliver, so it can be scrolled together with other content
class TileGrid extends StatelessWidget {
  const TileGrid({super.key, required this.tiles});

  static const _padding = 16.0, _spacing = 8.0, _maxWidth = 200.0;

  static int columnsFor(double width) =>
      ((width - 2 * _padding) / (_maxWidth + _spacing)).ceil();

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, 8),
      sliver: SliverGrid.list(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: _maxWidth,
          mainAxisExtent: 250,
          crossAxisSpacing: _spacing,
          mainAxisSpacing: _spacing,
        ),
        children: tiles,
      ),
    );
  }
}

class Tile extends StatelessWidget {
  const Tile({
    super.key,
    required this.image,
    required this.title,
    this.subtitle = '',
    required this.onTap,
  });

  final Widget image;
  final String title, subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onTap,
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Expanded(child: Center(child: image)),
          const SizedBox(height: 8),
          Text(title, maxLines: 1, overflow: .ellipsis),
          Text(
            subtitle,
            maxLines: 1,
            overflow: .ellipsis,
            style: AppText.small,
          ),
        ],
      ),
    );
  }
}

// Creates something
class NewTile extends StatelessWidget {
  const NewTile({super.key, required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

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
    title: title,
    onTap: onTap,
  );
}

class AlbumTile extends StatelessWidget {
  const AlbumTile(this.album, {super.key});

  final Album album;

  @override
  Widget build(BuildContext context) {
    return Tile(
      image: ClipRRect(
        borderRadius: AppSizes.radius,
        child: AspectRatio(
          aspectRatio: 1,
          child: Cover.file(
            album.coverPath,
            cacheWidth: 400,
            title: album.title,
            artist: album.artist,
          ),
        ),
      ),
      title: album.title,
      subtitle: album.artist,
      onTap: () => openAlbum(album),
    );
  }
}
