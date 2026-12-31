import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../service/player-service.dart';
import 'kit/page.dart';
import 'kit/theme.dart';
import 'library_page.dart';
import 'navigation.dart';
import 'player_bar.dart';
import 'player_layer.dart';
import 'queue_view.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      debugShowCheckedModeBanner: false,
      color: AppColors.background,
      textStyle: AppText.body,
      // Needed by the text field menu
      localizationsDelegates: const [DefaultCupertinoLocalizations.delegate],
      builder: (context, child) => IconTheme(
        data: const IconThemeData(color: AppColors.text, size: AppSizes.icon),
        child: child!,
      ),
      onGenerateRoute: (_) => pageRoute<void>(const _Shell()),
    );
  }
}

// The current page, with the queue at its side and the player bar below
class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  final _focus = FocusNode();
  bool _showQueue = false;

  @override
  void initState() {
    super.initState();
    // Leaves what it covers, so the shortcuts keep working
    playerOpen.addListener(_focus.requestFocus);
  }

  @override
  void dispose() {
    playerOpen.removeListener(_focus.requestFocus);
    _focus.dispose();
    super.dispose();
  }

  // Space, arrows to seek, Ctrl+arrows to skip, Ctrl+F to search and Escape to
  // close the full view
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return .ignored;
    final player = PlayerService.instance;
    final key = event.logicalKey;
    final ctrl = HardwareKeyboard.instance.isControlPressed;
    if (ctrl && key == .keyF) {
      openSearch();
      return .handled;
    }
    if (key == .escape && playerOpen.value) {
      playerOpen.value = false;
      return .handled;
    }
    final focused = primaryFocus?.context;
    if (focused?.findAncestorWidgetOfExactType<EditableText>() != null) {
      return .ignored;
    }
    if (key == .space) {
      if (event is KeyDownEvent) player.playOrPause();
    } else if (key == .arrowLeft) {
      ctrl ? player.previous() : player.seekBy(const Duration(seconds: -10));
    } else if (key == .arrowRight) {
      ctrl ? player.next() : player.seekBy(const Duration(seconds: 10));
    } else {
      return .ignored;
    }
    return .handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focus,
      autofocus: true, // The shortcuts work before clicking anything
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: Stack(
        children: [
          ValueListenableBuilder(
            valueListenable: playerOpen,
            builder: (context, open, child) =>
                ExcludeFocus(excluding: open, child: child!),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        child: Navigator(
                          key: navigatorKey,
                          onGenerateRoute: (_) =>
                              pageRoute<void>(const LibraryPage()),
                        ),
                      ),
                      if (_showQueue)
                        const SizedBox(width: 320, child: QueueView()),
                    ],
                  ),
                ),
                PlayerBar(
                  onQueue: () => setState(() => _showQueue = !_showQueue),
                ),
              ],
            ),
          ),
          const Positioned.fill(child: PlayerLayer()),
        ],
      ),
    );
  }
}
