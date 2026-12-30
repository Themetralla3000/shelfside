import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/widgets.dart';

import 'kit/page.dart';
import 'kit/theme.dart';
import 'library_page.dart';
import 'player_bar.dart';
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
  bool _showQueue = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Navigator(
                  onGenerateRoute: (_) => pageRoute<void>(const LibraryPage()),
                ),
              ),
              if (_showQueue) const SizedBox(width: 320, child: QueueView()),
            ],
          ),
        ),
        PlayerBar(onQueue: () => setState(() => _showQueue = !_showQueue)),
      ],
    );
  }
}
