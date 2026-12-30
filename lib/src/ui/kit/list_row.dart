import 'package:flutter/widgets.dart';

import 'pressable.dart';
import 'theme.dart';

class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.onTap,
  });

  final Widget? leading, trailing;
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        spacing: 12,
        children: [
          if (leading != null)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 24),
              child: leading,
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: selected
                      ? const TextStyle(fontWeight: FontWeight.w700)
                      : null,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: AppText.small(context),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
