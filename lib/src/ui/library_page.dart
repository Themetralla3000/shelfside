import 'package:material_ui/material_ui.dart';

import '../service/library-service.dart';
import 'home_page.dart';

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
              child: FilledButton.icon(
                icon: const Icon(Icons.folder_open),
                label: const Text('Choose folder'),
                onPressed: library.chooseFolder,
              ),
            ),
    );
  }
}
