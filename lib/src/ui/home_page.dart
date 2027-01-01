import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album_sort.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import '../service/playlist-service.dart';
import 'album_editor.dart';
import 'history_tab.dart';
import 'home_section.dart';
import 'kit/button.dart';
import 'kit/page.dart';
import 'kit/pressable.dart';
import 'kit/text_input.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'playlist_dialogs.dart';
import 'playlist_tile.dart';
import 'tile_grid.dart';
import 'track_row.dart';

// The albums and the playlists, or the search results
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _library = LibraryService.instance;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final narrow = AppSizes.isNarrow(context);
    final search = TextInput(
      placeholder: 'Search',
      color: AppColors.surface,
      focusNode: searchFocus,
      onChanged: (value) => setState(() => _query = value),
    );
    final buttons = [
      const _RadioButton(),
      const SizedBox(width: 8),
      AppButton(
        icon: LucideIcons.history,
        label: 'History',
        onPressed: () => Navigator.push(
          context,
          pageRoute<void>(const SubPage(title: 'History', child: HistoryTab())),
        ),
      ),
    ];
    final folder = [
      AppIconButton(
        icon: LucideIcons.refreshCw,
        label: 'Refresh library',
        onPressed: _library.refresh,
      ),
      AppIconButton(
        icon: LucideIcons.folderOpen,
        label: 'Change library folder',
        onPressed: _library.chooseFolder,
      ),
    ];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 12, 4),
          child: narrow
              ? Column(
                  spacing: 8,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: search,
                    ),
                    Row(children: [...buttons, const Spacer(), ...folder]),
                  ],
                )
              : Row(
                  children: [
                    SizedBox(width: 320, child: search),
                    const Spacer(),
                    ...buttons,
                    ...folder,
                  ],
                ),
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              ..._query.trim().isEmpty ? _sections() : _results(),
              const SliverPadding(
                padding: EdgeInsets.only(bottom: AppSizes.overhang),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _sections() => [
    HomeSection(
      title: 'Albums',
      tiles: [for (final album in _library.albums) AlbumTile(album)],
      lastTile: NewTile(title: 'Add album', onTap: () => addAlbum(context)),
      action: AppButton(
        icon: LucideIcons.arrowUpDown,
        label: _library.sort.label,
        // Cycles through the sort orders
        onPressed: () => setState(() {
          const sorts = AlbumSort.values;
          _library.setSort(sorts[(_library.sort.index + 1) % sorts.length]);
        }),
      ),
    ),
    ListenableBuilder(
      listenable: PlaylistService.instance,
      builder: (context, _) => HomeSection(
        title: 'Playlists',
        tiles: [
          for (final playlist in PlaylistService.instance.playlists)
            PlaylistTile(playlist),
        ],
        lastTile: NewTile(
          title: 'New playlist',
          onTap: () => showCreatePlaylist(context),
        ),
      ),
    ),
  ];

  List<Widget> _results() {
    final (albums, tracks) = _library.search(_query);
    return [
      TileGrid(tiles: [for (final album in albums) AlbumTile(album)]),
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
    ];
  }
}

// Plays the whole library shuffled, in the full view. Filled while it's on
class _RadioButton extends StatelessWidget {
  const _RadioButton();

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return ValueListenableBuilder(
      valueListenable: player.radio,
      builder: (context, on, _) => Pressable.builder(
        onPressed: () {
          playerOpen.value = true;
          if (on) return;
          player.playRadio([
            for (final album in LibraryService.instance.albums) ...album.tracks,
          ]);
        },
        builder: (active) {
          final color = on ? AppColors.background : AppColors.text;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: on
                  ? AppColors.text
                  : active
                  ? AppColors.highlight
                  : AppColors.surface,
              borderRadius: AppSizes.radius,
            ),
            child: Row(
              spacing: 8,
              children: [
                Icon(LucideIcons.radio, color: color),
                Text(
                  'Radio',
                  style: TextStyle(color: color, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
