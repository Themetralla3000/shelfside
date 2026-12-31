import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../domain/album.dart';
import '../service/player-service.dart';
import 'disc.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';

// The cover with the disc peeking out, a bit more on hover. Plays the album
class DiscCase extends StatefulWidget {
  const DiscCase({super.key, required this.album, required this.empty});

  static const size = 240.0, discSize = 226.0;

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

  // In the coordinates of the window
  Offset get position => _positionOf(context);
  Offset get discPosition => _positionOf(_disc.currentContext!);

  Offset _positionOf(BuildContext context) =>
      (context.findRenderObject()! as RenderBox).localToGlobal(Offset.zero);

  @override
  Widget build(BuildContext context) {
    final album = widget.album;
    final cover = album.coverPath;
    return Pressable.builder(
      label: 'Play',
      onPressed: () => PlayerService.instance.playTracks(album.tracks),
      builder: (active) => SizedBox(
        width: 310,
        height: DiscCase.size,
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
              width: DiscCase.size,
              height: DiscCase.size,
              clipBehavior: .antiAlias,
              decoration: BoxDecoration(
                color: AppColors.of(context).surface,
                borderRadius: AppSizes.radius,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x66000000),
                    offset: Offset(3, 0),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: cover == null
                  ? const Icon(LucideIcons.disc3, size: 96)
                  : Image.file(File(cover), cacheWidth: 480, fit: .cover),
            ),
          ],
        ),
      ),
    );
  }
}
