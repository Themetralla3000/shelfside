import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/library-service.dart';
import 'albums_tab.dart';
import 'kit/button.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'playlist_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              for (final (i, name) in ['Albums', 'Playlists'].indexed)
                Pressable(
                  onPressed: () => setState(() => _tab = i),
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    name,
                    style: AppText.heading.copyWith(
                      color: i == _tab ? AppColors.text : AppColors.muted,
                    ),
                  ),
                ),
              const Spacer(),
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
            index: _tab,
            children: const [AlbumsTab(), PlaylistList()],
          ),
        ),
      ],
    );
  }
}
