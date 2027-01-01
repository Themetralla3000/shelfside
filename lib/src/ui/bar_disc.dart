import 'package:flutter/widgets.dart';

import '../domain/album.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'disc.dart';
import 'disc_case.dart';
import 'kit/pressable.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// The playing disc, which overhangs the player bar and grows in the full view
class BarDisc extends StatelessWidget {
  const BarDisc({super.key, this.hidden = false});

  final bool hidden; // Doesn't spin, as every turn redraws the window

  static Rect placeIn(Size window) {
    final narrow = window.width < AppSizes.narrow;
    final size = narrow ? 92.0 : AppSizes.barDisc;
    return Rect.fromLTWH(
      narrow ? 10 : 20,
      window.height - (narrow ? 6 : 8) - size,
      size,
      size,
    );
  }

  @override
  Widget build(BuildContext context) {
    final player = PlayerService.instance;
    return StreamBuilder(
      stream: player.currentTrack,
      initialData: player.current,
      builder: (context, snapshot) {
        final track = snapshot.data;
        if (track == null) return const SizedBox.shrink();
        final album = LibraryService.instance.albumOf(track);
        return _Arrival(
          key: ValueKey(album?.path),
          album: album,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x73000000),
                  offset: Offset(0, 5),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Pressable.builder(
              label: 'Player',
              radius: const BorderRadius.all(Radius.circular(100)),
              onPressed: () => playerOpen.value = !playerOpen.value,
              builder: (_) => ClipOval(
                child: StreamBuilder(
                  stream: player.playing,
                  initialData: player.isPlaying,
                  builder: (context, snapshot) => Disc(
                    imagePath: track.discPath,
                    size: AppSizes.barDisc,
                    spinning: snapshot.data! && !hidden,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Brings the disc to the bar: out of its case if it's on screen, or else
// falling from above
class _Arrival extends StatefulWidget {
  const _Arrival({super.key, required this.album, required this.child});

  final Album? album;
  final Widget child;

  @override
  State<_Arrival> createState() => _ArrivalState();
}

class _ArrivalState extends State<_Arrival>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(vsync: this);

  // Relative to the place in the bar. Null when it doesn't come from a case
  Offset? _start;
  late Rect _cover;
  double _scale = 1; // Of the place in the bar

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final window = MediaQuery.sizeOf(context);
    if (_animation.status != .dismissed) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.value = 1;
      return;
    }
    final album = widget.album;
    final from = album == null ? null : DiscCase.keyOf(album).currentState;
    if (from != null && from.visible && !playerOpen.value) {
      final place = BarDisc.placeIn(window);
      _scale = place.width / AppSizes.barDisc;
      _start = (from.discPosition - place.topLeft) / _scale;
      _cover =
          (from.position - place.topLeft) / _scale &
          const Size.square(AppSizes.cover) / _scale;
    }
    _animation.duration = Duration(milliseconds: _start == null ? 420 : 800);
    _animation.forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _animation,
    builder: (context, child) {
      final start = _start;
      return start == null ? _fall(child!) : _fly(start, child!);
    },
    child: widget.child,
  );

  Widget _fall(Widget child) {
    final height =
        1 - const Cubic(0.2, 0.8, 0.3, 1).transform(_animation.value);
    return Transform.translate(
      offset: Offset(0, -70 * height),
      child: Transform.scale(
        scale: 1 + 0.06 * height,
        child: Opacity(opacity: 1 - height, child: child),
      ),
    );
  }

  // Out to the right and down to the bar, in a single curve
  Widget _fly(Offset start, Widget child) {
    final t = Curves.easeInOut.transform(_animation.value), u = 1 - t;
    final out = start.translate(230, 0);
    final down = Offset(start.dx + 90, start.dy * 0.3);
    final bigger = DiscCase.discSize / AppSizes.barDisc / _scale;
    return ClipPath(
      clipper: _Behind(_cover),
      child: Transform.translate(
        offset:
            start * (u * u * u) +
            out * (3 * u * u * t) +
            down * (3 * u * t * t),
        child: Transform.scale(
          alignment: .topLeft,
          scale: bigger + (1 - bigger) * t,
          child: child,
        ),
      ),
    );
  }
}

// Leaves out what the cover hides
class _Behind extends CustomClipper<Path> {
  const _Behind(this.cover);

  final Rect cover;

  @override
  Path getClip(Size size) => Path()
    ..fillType = .evenOdd
    ..addRect(const Rect.fromLTRB(-1e4, -1e4, 1e4, 1e4))
    ..addRect(cover);

  @override
  bool shouldReclip(_Behind oldClipper) => cover != oldClipper.cover;
}
