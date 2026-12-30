import 'package:flutter/widgets.dart';

// State shared with the shortcuts and the player bar, which are outside the pages
final navigatorKey = GlobalKey<NavigatorState>();
final homeTab = ValueNotifier(0);
final searchFocus = FocusNode();

void openSearch() {
  navigatorKey.currentState?.popUntil((route) => route.isFirst);
  homeTab.value = 0;
  // The search field cannot get the focus until its tab is visible
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => searchFocus.requestFocus(),
  );
}
