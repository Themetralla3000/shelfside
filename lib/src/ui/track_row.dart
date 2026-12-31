import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/track.dart';
import '../service/queue-service.dart';
import 'format.dart';
import 'kit/button.dart';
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

  @override
  Widget build(BuildContext context) {
    final queue = QueueService.instance;
    final track = widget.track;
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
                  opacity: _hovered || _focused ? 1 : 0,
                  duration: const Duration(milliseconds: 120),
                  alwaysIncludeSemantics: true,
                  child: Row(
                    children:
                        widget.actions ??
                        [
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
                ),
                const SizedBox(width: 12),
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
