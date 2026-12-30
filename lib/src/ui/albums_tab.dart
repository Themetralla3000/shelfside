import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album_sort.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'album_grid.dart';
import 'album_page.dart';
import 'kit/button.dart';
import 'kit/page.dart';
import 'kit/text_input.dart';
import 'navigation.dart';
import 'track_row.dart';

class AlbumsTab extends StatefulWidget {
  const AlbumsTab({super.key});

  @override
  State<AlbumsTab> createState() => _AlbumsTabState();
}

class _AlbumsTabState extends State<AlbumsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final library = LibraryService.instance;
    final (albums, tracks) = library.search(_query);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: TextInput(
                  placeholder: 'Search',
                  focusNode: searchFocus,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              AppButton(
                icon: LucideIcons.arrowUpDown,
                label: library.sort.label,
                // Cycles through the sort orders
                onPressed: () => setState(() {
                  const sorts = AlbumSort.values;
                  library.setSort(
                    sorts[(library.sort.index + 1) % sorts.length],
                  );
                }),
              ),
            ],
          ),
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              AlbumGrid(
                albums: albums,
                onTap: (album) =>
                    Navigator.of(context)
                        .push(pageRoute<void>(AlbumPage(album: album))),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                sliver: SliverList.builder(
                  itemCount: tracks.length,
                  itemBuilder: (context, i) => TrackRow(
                    track: tracks[i],
                    leading: const Icon(LucideIcons.music),
                    subtitle: tracks[i].artist,
                    onTap: () => PlayerService.instance.playTracks([tracks[i]]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
