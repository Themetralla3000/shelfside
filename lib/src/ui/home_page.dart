import 'package:material_ui/material_ui.dart';

import '../service/library-service.dart';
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
          Row(
            children: [
              const Expanded(
                child: TabBar(
                  tabs: [
                    Tab(text: 'Albums'),
                    Tab(text: 'Playlists'),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.folder_open),
                tooltip: 'Change library folder',
                onPressed: LibraryService.instance.chooseFolder,
              ),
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
