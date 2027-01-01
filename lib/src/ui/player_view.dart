import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/player_style.dart';
import '../domain/track.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import '../service/player-style-service.dart';
import 'cover.dart';
import 'kit/button.dart';
import 'kit/list_row.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'player_controls.dart';
import 'player_layer.dart';

// The player bar as a full view. The disc is drawn over it, see PlayerLayer
class PlayerView extends StatelessWidget {
  const PlayerView({
    super.key,
    required this.layout,
    required this.style,
    required this.quiet,
  });

  final PlayerLayout layout;
  final PlayerStyle style;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return MouseRegion(
      cursor: quiet ? SystemMouseCursors.none : MouseCursor.defer,
      child: StreamBuilder(
        stream: player.currentTrack,
        initialData: player.current,
        builder: (context, snapshot) {
          final track = snapshot.data;
          return Stack(
            children: [
              if (track != null)
                ...style == .openCase && !layout.portrait
                    ? _case(track)
                    : _side(context, track),
              Positioned(
                left: 12,
                right: 12,
                top: 12,
                child: _Controls(
                  quiet: quiet,
                  child: Row(
                    children: [
                      AppIconButton(
                        icon: LucideIcons.chevronDown,
                        label: 'Close',
                        onPressed: () => playerOpen.value = false,
                      ),
                      const Spacer(),
                      AppButton(
                        icon: switch (style) {
                          .disc => LucideIcons.disc3,
                          .openCase => LucideIcons.columns2,
                          .cover => LucideIcons.image,
                        },
                        label: style.label,
                        onPressed: PlayerStyleService.instance.next,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // The disc or the cover, with everything else at its side or below
  List<Widget> _side(BuildContext context, Track track) => [
    if (style != .disc)
      Positioned.fromRect(rect: layout.cover, child: _Cover(track)),
    if (style == .openCase) _tray(),
    Positioned(
      left: layout.portrait ? 12 : layout.cover.right + 60,
      right: layout.portrait ? 12 : 60,
      top: layout.portrait ? layout.cover.bottom + 28 : 56,
      bottom: layout.portrait ? 12 : 56,
      child: Align(
        alignment: layout.portrait ? .topLeft : .centerLeft,
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: .start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 12, bottom: 8),
                  child: _RadioLabel(),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    track.title,
                    maxLines: 3,
                    overflow: .ellipsis,
                    style: AppText.titleIn(context),
                  ),
                ),
                _AlbumLink(track),
                _Controls(
                  quiet: quiet,
                  collapses: true,
                  child: const Column(
                    crossAxisAlignment: .start,
                    children: [
                      SizedBox(height: 20),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: SeekBar(),
                      ),
                      SizedBox(height: 8),
                      Padding(
                        padding: EdgeInsets.only(left: 2, right: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            alignment: .spaceBetween,
                            crossAxisAlignment: .center,
                            children: [
                              PlayerButtons(circle: 60),
                              VolumeSlider(),
                            ],
                          ),
                        ),
                      ),
                      _Next(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ];

  Widget _tray() => Positioned.fromRect(
    rect: layout.cover.shift(
      Offset(layout.cover.width + (layout.portrait ? 0 : 3), 0),
    ),
    child: const ColoredBox(color: AppColors.surface),
  );

  // The cover and the tray of the disc, with everything else below
  List<Widget> _case(Track track) => [
    Positioned.fromRect(rect: layout.cover, child: _Cover(track)),
    _tray(),
    Positioned(
      left: layout.cover.left,
      width: layout.cover.width * 2,
      top: layout.cover.bottom + 20,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        track.title,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: AppText.heading,
                      ),
                    ),
                    _AlbumLink(track),
                  ],
                ),
              ),
              _Controls(quiet: quiet, child: const PlayerButtons(circle: 60)),
              Expanded(
                child: Row(
                  mainAxisAlignment: .end,
                  spacing: 20,
                  children: [
                    const Flexible(child: _RadioLabel()),
                    _Controls(quiet: quiet, child: const VolumeSlider()),
                  ],
                ),
              ),
            ],
          ),
          _Controls(
            quiet: quiet,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SeekBar(),
            ),
          ),
        ],
      ),
    ),
  ];
}

// Fades out when quiet, and optionally gives up its room
class _Controls extends StatelessWidget {
  const _Controls({
    required this.quiet,
    this.collapses = false,
    required this.child,
  });

  final bool quiet, collapses;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const duration = Duration(milliseconds: 500);
    final fading = AnimatedOpacity(
      opacity: quiet ? 0 : 1,
      duration: duration,
      child: child,
    );
    if (!collapses) return fading;
    return ClipRect(
      child: AnimatedAlign(
        alignment: .topLeft,
        heightFactor: quiet ? 0 : 1,
        duration: duration,
        curve: Curves.easeInOutCubic,
        child: fading,
      ),
    );
  }
}

class _Cover extends StatelessWidget {
  const _Cover(this.track);

  final Track track;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: .antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppSizes.radius,
      ),
      child: Cover.file(
        track.coverPath,
        title: LibraryService.instance.albumOf(track)?.title ?? track.title,
        artist: track.artist,
      ),
    );
  }
}

class _RadioLabel extends StatelessWidget {
  const _RadioLabel();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: PlayerService.instance.radio,
    builder: (context, on, _) => on
        ? const Row(
            mainAxisSize: .min,
            spacing: 8,
            children: [
              Icon(LucideIcons.radio, color: AppColors.muted),
              Text('Radio', style: TextStyle(color: AppColors.muted)),
            ],
          )
        : const SizedBox.shrink(),
  );
}

class _AlbumLink extends StatelessWidget {
  const _AlbumLink(this.track);

  final Track track;

  @override
  Widget build(BuildContext context) {
    final album = LibraryService.instance.albumOf(track);
    return Pressable(
      onPressed: album == null ? null : () => openAlbum(album),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        [track.artist, ?album?.title].join(' · '),
        maxLines: 1,
        overflow: .ellipsis,
        style: const TextStyle(color: AppColors.muted),
      ),
    );
  }
}

// The upcoming tracks of the queue
class _Next extends StatelessWidget {
  const _Next();

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return StreamBuilder(
      stream: player.queueChanges,
      initialData: player.queue,
      builder: (context, snapshot) {
        final (tracks, index) = snapshot.data!;
        final next = tracks.indexed.skip(index + 1).take(3);
        if (next.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: .start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 24, 12, 4),
              child: Text('Next', style: AppText.small),
            ),
            for (final (i, track) in next)
              ListRow(
                leading: SizedBox.square(dimension: 40, child: _Cover(track)),
                title: track.title,
                subtitle: track.artist,
                onTap: () => player.jump(i),
              ),
          ],
        );
      },
    );
  }
}
