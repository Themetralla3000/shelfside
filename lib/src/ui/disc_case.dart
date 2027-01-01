import 'package:flutter/widgets.dart';

import '../domain/album.dart';
import '../service/player-service.dart';
import 'cover.dart';
import 'disc.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// The cover with the disc peeking out, a bit more on hover. Plays the album
class DiscCase extends StatefulWidget {
  const DiscCase({super.key, required this.album, required this.empty});

  static const discSize = 226.0;

  // To find the case the playing disc comes from
  static GlobalKey<DiscCaseState> keyOf(Album album) => GlobalObjectKey(album);

  final Album album;
  final bool empty;

  @override
  State<DiscCase> createState() => DiscCaseState();
}

class DiscCaseState extends State<DiscCase> {
  final _disc = GlobalKey();

  bool get visible => ModalRoute.of(context)?.isCurrent ?? false;

  // In the coordinates of the player layer
  Offset get position => _positionOf(context);
  Offset get discPosition => _positionOf(_disc.currentContext!);

  Offset _positionOf(BuildContext context) =>
      (context.findRenderObject()! as RenderBox).localToGlobal(
        .zero,
        ancestor: shellKey.currentContext!.findRenderObject(),
      );

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    return Pressable.builder(
      label: 'Play',
      onPressed: () => PlayerService.instance.playTracks(album.tracks),
      builder: (active) => SizedBox(
        width: 310,
        height: AppSizes.cover,
        child: Stack(
          clipBehavior: .none,
          children: [
            Positioned(
              left: 84,
              top: 7,
              child: AnimatedSlide(
                offset: Offset(active ? 0.12 : 0, 0),
                duration: const Duration(milliseconds: 260),
                curve: const Cubic(0.2, 0.7, 0.2, 1),
                child: AnimatedOpacity(
                  opacity: widget.empty ? 0 : 1,
                  // It leaves at once, as the one flying to the bar replaces it
                  duration: Duration(milliseconds: widget.empty ? 0 : 200),
                  child: Disc(
                    key: _disc,
                    imagePath: album.tracks.first.discPath,
                    size: DiscCase.discSize,
                    spinning: false,
                  ),
                ),
              ),
            ),
            Container(
              width: AppSizes.cover,
              height: AppSizes.cover,
              clipBehavior: .antiAlias,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppSizes.radius,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x66000000),
                    offset: Offset(3, 0),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Cover.file(
                album.coverPath,
                cacheWidth: 480,
                title: album.title,
                artist: album.artist,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
