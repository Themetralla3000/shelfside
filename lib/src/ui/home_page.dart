import 'package:flutter/widgets.dart';

import 'albums_tab.dart';
import 'history_tab.dart';
import 'home_header.dart';
import 'navigation.dart';
import 'playlist_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: homeTab,
      // Keeps the search and the scroll of the hidden tabs
      builder: (context, tab, _) => IndexedStack(
        index: tab,
        children: const [
          AlbumsTab(),
          Column(
            children: [
              HomeHeader(tab: 1),
              Expanded(child: PlaylistList()),
            ],
          ),
          Column(
            children: [
              HomeHeader(tab: 2),
              Expanded(child: HistoryTab()),
            ],
          ),
        ],
      ),
    );
  }
}
