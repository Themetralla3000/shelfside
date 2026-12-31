import 'package:flutter/widgets.dart';

import '../domain/album.dart';
import 'album_page.dart';
import 'kit/page.dart';

// State shared with the shortcuts and the player bar, which are outside the pages
final navigatorKey = GlobalKey<NavigatorState>();
final homeTab = ValueNotifier(0);
final searchFocus = FocusNode();

void _goHome() => navigatorKey.currentState?.popUntil((route) => route.isFirst);

void openAlbum(Album album) {
  _goHome();
  navigatorKey.currentState?.push(pageRoute<void>(AlbumPage(album: album)));
}

void openSearch() {
  _goHome();
  homeTab.value = 0;
  // The search field cannot get the focus until its tab is visible
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => searchFocus.requestFocus())
    ..ensureVisualUpdate(); // There may be no frame coming
}
