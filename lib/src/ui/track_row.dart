import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/track.dart';
import '../service/queue-service.dart';
import 'format.dart';
import 'kit/button.dart';
import 'kit/list_row.dart';
import 'kit/theme.dart';
import 'playlist_dialogs.dart';

// A track with its duration and the actions to queue it
class TrackRow extends StatelessWidget {
  const TrackRow({
    super.key,
    required this.track,
    required this.leading,
    this.subtitle,
    this.selected = false,
    required this.onTap,
  });

  final Track track;
  final Widget leading;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final queue = QueueService.instance;
    return ListRow(
      leading: leading,
      title: track.title,
      subtitle: subtitle,
      selected: selected,
      trailing: Row(
        mainAxisSize: .min,
        children: [
          Text(formatDuration(track.duration), style: AppText.small(context)),
          const SizedBox(width: 8),
          AppIconButton(
            icon: LucideIcons.listStart,
            label: 'Play next',
            onPressed: () => queue.playNext(track),
          ),
          AppIconButton(
            icon: LucideIcons.listEnd,
            label: 'Add to queue',
            onPressed: () => queue.append(track),
          ),
          AppIconButton(
            icon: LucideIcons.listPlus,
            label: 'Add to playlist',
            onPressed: () => showAddToPlaylist(context, track),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
