import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/library-service.dart';
import 'home_page.dart';
import 'kit/button.dart';

// The home page, or the folder prompt while there is no library
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final library = LibraryService.instance;
    return ListenableBuilder(
      listenable: library,
      builder: (context, _) => library.hasFolder
          // The key discards the state of the previous library
          ? HomePage(key: ObjectKey(library.albums))
          : Center(
              child: AppButton(
                icon: LucideIcons.folderOpen,
                label: 'Choose folder',
                onPressed: library.chooseFolder,
              ),
            ),
    );
  }
}
