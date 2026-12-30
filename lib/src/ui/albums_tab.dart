import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/library-service.dart';
import '../service/player-service.dart';
import 'album_grid.dart';
import 'album_page.dart';
import 'format.dart';
import 'kit/list_row.dart';
import 'kit/page.dart';
import 'kit/text_input.dart';
import 'kit/theme.dart';
import 'navigation.dart';

class AlbumsTab extends StatefulWidget {
  const AlbumsTab({super.key});

  @override
  State<AlbumsTab> createState() => _AlbumsTabState();
}

class _AlbumsTabState extends State<AlbumsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final (albums, tracks) = LibraryService.instance.search(_query);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: TextInput(
            placeholder: 'Search',
            focusNode: searchFocus,
            onChanged: (value) => setState(() => _query = value),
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
                  itemBuilder: (context, i) => ListRow(
                    leading: const Icon(LucideIcons.music),
                    title: tracks[i].title,
                    subtitle: tracks[i].artist,
                    trailing: Text(
                      formatDuration(tracks[i].duration),
                      style: AppText.small,
                    ),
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
