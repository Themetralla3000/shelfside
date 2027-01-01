import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/track.dart';
import '../service/queue-service.dart';
import 'format.dart';
import 'kit/button.dart';
import 'kit/dialog.dart';
import 'kit/list_row.dart';
import 'kit/theme.dart';
import 'playlist_dialogs.dart';

// A track with its duration. The actions show on hover, by default to queue it
class TrackRow extends StatefulWidget {
  const TrackRow({
    super.key,
    required this.track,
    required this.leading,
    this.subtitle,
    this.selected = false,
    this.divider = false,
    this.actions,
    required this.onTap,
  });

  final Track track;
  final Widget leading;
  final String? subtitle;
  final bool selected;
  final bool divider; // A line above
  final List<Widget>? actions;
  final VoidCallback onTap;

  @override
  State<TrackRow> createState() => _TrackRowState();
}

class _TrackRowState extends State<TrackRow> {
  bool _hovered = false, _focused = false;

  // Without hover, the actions are in a dialog
  Future<void> _showActions() {
    final queue = QueueService.instance;
    final track = widget.track;
    Widget action(IconData icon, String title, VoidCallback onTap) => ListRow(
      leading: Icon(icon),
      title: title,
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
    return showAppDialog<void>(
      context,
      title: track.title,
      children: (_) => [
        action(LucideIcons.listStart, 'Play next', () => queue.playNext(track)),
        action(LucideIcons.listEnd, 'Add to queue', () => queue.append(track)),
        action(
          LucideIcons.listPlus,
          'Add to playlist',
          () => showAddToPlaylist(context, track),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final queue = QueueService.instance;
    final track = widget.track;
    final narrow = AppSizes.isNarrow(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (v) => setState(() => _focused = v),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: widget.divider
                ? const Border(top: BorderSide(color: AppColors.highlight))
                : null,
          ),
          child: ListRow(
            leading: widget.leading,
            title: track.title,
            subtitle: widget.subtitle,
            selected: widget.selected,
            trailing: Row(
              mainAxisSize: .min,
              children: [
                AnimatedOpacity(
                  opacity: narrow || _hovered || _focused ? 1 : 0,
                  duration: const Duration(milliseconds: 120),
                  alwaysIncludeSemantics: true,
                  child: Row(
                    children:
                        widget.actions ??
                        (narrow
                            ? [
                                AppIconButton(
                                  icon: LucideIcons.ellipsisVertical,
                                  label: 'More',
                                  color: AppColors.muted,
                                  onPressed: _showActions,
                                ),
                              ]
                            : [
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
                                  onPressed: () =>
                                      showAddToPlaylist(context, track),
                                ),
                              ]),
                  ),
                ),
                if (!narrow) const SizedBox(width: 12),
                if (!narrow || widget.actions == null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 40),
                    child: Text(
                      formatDuration(track.duration),
                      textAlign: .right,
                      style: AppText.small,
                    ),
                  ),
              ],
            ),
            onTap: widget.onTap,
          ),
        ),
      ),
    );
  }
}
