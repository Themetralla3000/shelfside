import 'package:flutter/widgets.dart';

import '../service/history-service.dart';
import '../service/player-service.dart';
import 'album_grid.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'track_row.dart';

class HistoryTab extends StatelessWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    final history = HistoryService.instance;
    return ListenableBuilder(
      listenable: history,
      builder: (context, _) {
        final tracks = history.mostPlayed;
        return CustomScrollView(
          slivers: [
            const _Heading('Most played'),
            if (tracks.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'Nothing played yet',
                    style: AppText.small(context),
                  ),
                ),
              ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverList.builder(
                itemCount: tracks.length,
                itemBuilder: (context, i) => TrackRow(
                  track: tracks[i],
                  leading: Text(
                    '${history.playsOf(tracks[i])}×',
                    style: AppText.small(context),
                  ),
                  subtitle: tracks[i].artist,
                  onTap: () =>
                      PlayerService.instance.playTracks(tracks, index: i),
                ),
              ),
            ),
            const _Heading('Not played in a while'),
            AlbumGrid(albums: history.forgotten, onTap: openAlbum),
            const SliverPadding(
              padding: EdgeInsets.only(bottom: AppSizes.overhang),
            ),
          ],
        );
      },
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
    sliver: SliverToBoxAdapter(child: Text(text, style: AppText.heading)),
  );
}
