import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/library-service.dart';
import 'kit/button.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// The tabs, with the actions of the current one at the right
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.tab, this.actions = const []});

  final int tab;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          for (final (i, name) in ['Albums', 'Playlists', 'History'].indexed)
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
          Expanded(
            child: Row(mainAxisAlignment: .end, children: actions),
          ),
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
    );
  }
}
