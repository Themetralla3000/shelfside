import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/library-service.dart';
import 'albums_tab.dart';
import 'history_tab.dart';
import 'kit/button.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'playlist_list.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: homeTab,
      builder: (context, tab, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Row(
              children: [
                for (final (i, name) in [
                  'Albums',
                  'Playlists',
                  'History',
                ].indexed)
                  Pressable(
                    onPressed: () => homeTab.value = i,
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      name,
                      style: AppText.heading.copyWith(
                        color: i == tab
                            ? AppColors.text
                            : AppColors.of(context).muted,
                      ),
                    ),
                  ),
                const Spacer(),
                AppIconButton(
                  icon: LucideIcons.refreshCw,
                  label: 'Refresh library',
                  onPressed: LibraryService.instance.refresh,
                ),
                AppIconButton(
                  icon: LucideIcons.folderOpen,
                  label: 'Change library folder',
                  onPressed: LibraryService.instance.chooseFolder,
                ),
              ],
            ),
          ),
          Expanded(
            // Keeps the search and the scroll of the hidden tab
            child: IndexedStack(
              index: tab,
              children: const [AlbumsTab(), PlaylistList(), HistoryTab()],
            ),
          ),
        ],
      ),
    );
  }
}
