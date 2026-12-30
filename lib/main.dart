import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import 'src/service/library-service.dart';
import 'src/service/playlist-service.dart';
import 'src/ui/album_grid.dart';
import 'src/ui/album_page.dart';
import 'src/ui/player_bar.dart';
import 'src/ui/queue_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  const root = '/var/mnt/data/musica-biblioteca';
  await LibraryService.instance.load(root);
  PlaylistService.instance.load(root, LibraryService.instance.albums);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: Scaffold(
        // Nested navigator, so the player bar stays visible on every page
        body: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (context) => AlbumGrid(
              albums: LibraryService.instance.albums,
              onTap: (album) => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => AlbumPage(album: album)),
              ),
            ),
          ),
        ),
        endDrawer: const Drawer(child: QueueView()),
        bottomNavigationBar: const PlayerBar(),
      ),
    );
  }
}
