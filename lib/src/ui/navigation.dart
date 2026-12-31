import 'package:flutter/widgets.dart';

import '../domain/album.dart';
import 'album_page.dart';
import 'kit/page.dart';

// State shared with the shortcuts and the player bar, which are outside the pages
final navigatorKey = GlobalKey<NavigatorState>();
final homeTab = ValueNotifier(0);
final searchFocus = FocusNode();
final openedAlbum = ValueNotifier<Album?>(null);
Route<void>? _albumRoute;

void _goHome() => navigatorKey.currentState?.popUntil((route) => route.isFirst);

void openAlbum(Album album) {
  _goHome();
  final route = _albumRoute = pageRoute<void>(AlbumPage(album: album));
  openedAlbum.value = album;
  navigatorKey.currentState?.push(route).then((_) {
    // Unless it was closed to open another one
    if (_albumRoute == route) openedAlbum.value = null;
  });
}

void openSearch() {
  _goHome();
  homeTab.value = 0;
  // The search field cannot get the focus until its tab is visible
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => searchFocus.requestFocus())
    ..ensureVisualUpdate(); // There may be no frame coming
}
