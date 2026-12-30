import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'theme.dart';

Route<T> pageRoute<T>(Widget page) => PageRouteBuilder<T>(
  transitionDuration: Duration.zero,
  reverseTransitionDuration: Duration.zero,
  pageBuilder: (context, _, _) =>
      ColoredBox(color: AppColors.of(context).background, child: page),
);

// A page with a back button on top
class SubPage extends StatelessWidget {
  const SubPage({
    super.key,
    this.title = '',
    this.actions = const [],
    required this.child,
  });

  final String title;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              AppIconButton(
                icon: LucideIcons.arrowLeft,
                label: 'Back',
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppText.heading,
                ),
              ),
              ...actions,
            ],
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
