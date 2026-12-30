import 'package:material_ui/material_ui.dart';

import '../service/library-service.dart';
import '../service/player-service.dart';
import 'album_grid.dart';
import 'album_page.dart';
import 'format.dart';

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
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search',
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        Expanded(
          child: CustomScrollView(
            slivers: [
              AlbumGrid(
                albums: albums,
                onTap: (album) => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => AlbumPage(album: album)),
                ),
              ),
              SliverList.builder(
                itemCount: tracks.length,
                itemBuilder: (context, i) => ListTile(
                  leading: const Icon(Icons.music_note),
                  title: Text(tracks[i].title),
                  subtitle: Text(tracks[i].artist),
                  trailing: Text(formatDuration(tracks[i].duration)),
                  onTap: () => PlayerService.instance.playTracks([tracks[i]]),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
