import 'package:flutter/widgets.dart';

import '../domain/album.dart';
import 'album_page.dart';
import 'kit/page.dart';

// Shared with the shortcuts and the player bar, which are outside the pages
final navigatorKey = GlobalKey<NavigatorState>();
final shellKey = GlobalKey(); // Everything but the system bars
final searchFocus = FocusNode();
final playerOpen = ValueNotifier(false); // The full view of the player
Route<void>? _albumRoute;

// Over the current page, but only one at a time as they have global keys
void openAlbum(Album album) {
  playerOpen.value = false;
  final navigator = navigatorKey.currentState!;
  final open = _albumRoute;
  if (open != null && open.isActive) {
    navigator
      ..popUntil((route) => route == open)
      ..pop();
  }
  navigator.push(_albumRoute = pageRoute<void>(AlbumPage(album: album)));
}

void openSearch() {
  playerOpen.value = false;
  navigatorKey.currentState?.popUntil((route) => route.isFirst);
  // The search field cannot get the focus until the home page is visible
  WidgetsBinding.instance
    ..addPostFrameCallback((_) => searchFocus.requestFocus())
    ..ensureVisualUpdate(); // There may be no frame coming
}
