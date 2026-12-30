import 'package:material_ui/material_ui.dart';

import '../service/library-service.dart';
import 'album_grid.dart';
import 'album_page.dart';
import 'playlist_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Albums'),
              Tab(text: 'Playlists'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                AlbumGrid(
                  albums: LibraryService.instance.albums,
                  onTap: (album) => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AlbumPage(album: album)),
                  ),
                ),
                const PlaylistList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
