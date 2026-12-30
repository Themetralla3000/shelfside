import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album_sort.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'album_grid.dart';
import 'home_header.dart';
import 'kit/button.dart';
import 'kit/text_input.dart';
import 'kit/theme.dart';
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
        HomeHeader(
          tab: 0,
          actions: [
            Flexible(
              child: SizedBox(
                width: 280,
                child: TextInput(
                  placeholder: 'Search',
                  color: AppColors.of(context).surface,
                  focusNode: searchFocus,
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
            ),
            const SizedBox(width: 8),
            AppButton(
              icon: LucideIcons.arrowUpDown,
              label: library.sort.label,
              // Cycles through the sort orders
              onPressed: () => setState(() {
                const sorts = AlbumSort.values;
                library.setSort(sorts[(library.sort.index + 1) % sorts.length]);
              }),
            ),
          ],
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              AlbumGrid(albums: albums, onTap: openAlbum),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  12,
                  0,
                  12,
                  AppSizes.overhang,
                ),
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
