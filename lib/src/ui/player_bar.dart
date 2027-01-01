import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../service/library-service.dart';
import '../service/player-service.dart';
import 'kit/button.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'player_controls.dart';

class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key, required this.onQueue});

  final VoidCallback onQueue;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    final narrow = AppSizes.isNarrow(context);
    final track = StreamBuilder(
      stream: player.currentTrack,
      initialData: player.current,
      builder: (context, snapshot) {
        final track = snapshot.data;
        final album = track == null
            ? null
            : LibraryService.instance.albumOf(track);
        return Pressable(
          onPressed: album == null ? null : () => openAlbum(album),
          padding: const EdgeInsets.all(8),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .start,
              children: [
                Text(
                  track?.title ?? '',
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  track?.artist ?? '',
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppText.small,
                ),
              ],
            ),
          ),
        );
      },
    );
    final queue = AppIconButton(
      icon: LucideIcons.listMusic,
      label: 'Queue',
      onPressed: onQueue,
    );
    return Container(
      height: AppSizes.bar,
      color: AppColors.surface,
      padding: EdgeInsets.only(left: narrow ? 10 : 20, right: narrow ? 4 : 16),
      child: Row(
        // The disc is drawn over the pages, see BarDisc
        children: narrow
            ? [
                const SizedBox(width: 92 + 4),
                Expanded(child: track),
                const PlayerButtons(compact: true),
                queue,
              ]
            : [
                const SizedBox(width: AppSizes.barDisc + 8),
                SizedBox(width: 206, child: track),
                const SizedBox(width: 12),
                const PlayerButtons(),
                const SizedBox(width: 16),
                const Expanded(child: SeekBar()),
                const SizedBox(width: 24),
                const VolumeSlider(),
                const SizedBox(width: 12),
                queue,
              ],
      ),
    );
  }
}
