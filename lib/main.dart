import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import 'src/service/library-service.dart';
import 'src/service/media-session-service.dart';
import 'src/service/playlist-service.dart';
import 'src/ui/home_page.dart';
import 'src/ui/player_bar.dart';
import 'src/ui/queue_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await MediaSessionService.init();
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
          onGenerateRoute: (_) =>
              MaterialPageRoute(builder: (_) => const HomePage()),
        ),
        endDrawer: const Drawer(child: QueueView()),
        bottomNavigationBar: const PlayerBar(),
      ),
    );
  }
}
