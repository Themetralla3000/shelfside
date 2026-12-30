import 'package:material_ui/material_ui.dart';

import 'albums_tab.dart';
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
              children: [const AlbumsTab(), const PlaylistList()],
            ),
          ),
        ],
      ),
    );
  }
}
