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
    return Container(
      height: AppSizes.bar,
      color: AppColors.surface,
      padding: const EdgeInsets.only(left: 20, right: 16),
      child: Row(
        children: [
          // The disc is drawn over the pages, see BarDisc
          const SizedBox(width: AppSizes.barDisc + 8),
          StreamBuilder(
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
                  width: 190,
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
          ),
          const SizedBox(width: 12),
          const PlayerButtons(),
          const SizedBox(width: 16),
          const Expanded(child: SeekBar()),
          const SizedBox(width: 24),
          const VolumeSlider(),
          const SizedBox(width: 12),
          AppIconButton(
            icon: LucideIcons.listMusic,
            label: 'Queue',
            onPressed: onQueue,
          ),
        ],
      ),
    );
  }
}
