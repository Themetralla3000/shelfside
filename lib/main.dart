import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart';

import 'src/service/library-service.dart';
import 'src/service/media-session-service.dart';
import 'src/service/player-style-service.dart';
import 'src/service/session-service.dart';
import 'src/ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await MediaSessionService.init();
  await LibraryService.instance.init();
  await PlayerStyleService.instance.init();
  await SessionService.instance.init();

  runApp(const App());
}
