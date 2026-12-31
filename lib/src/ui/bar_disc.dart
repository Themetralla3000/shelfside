import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

import '../domain/album.dart';
import '../service/library-service.dart';
import '../service/player-service.dart';
import 'disc.dart';
import 'disc_case.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// The playing disc, which overhangs the player bar
class BarDisc extends StatelessWidget {
  const BarDisc({super.key});

  static const left = 20.0, bottom = 8.0;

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
          key: ValueKey(p.dirname(track.path)),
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
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                // The title next to it does the same for the keyboard
                excludeFromSemantics: true,
                onTap: album == null ? null : () => openAlbum(album),
                child: ClipOval(
                  child: StreamBuilder(
                    stream: player.playing,
                    initialData: player.isPlaying,
                    builder: (context, snapshot) => Disc(
                      imagePath: track.discPath,
                      size: AppSizes.barDisc,
                      spinning: snapshot.data!,
                    ),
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
  late double _caseEdge;

  // The part of the animation spent getting out of the case
  static const _out = 0.4;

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
    if (from != null && from.visible) {
      final end = Offset(
        BarDisc.left,
        window.height - BarDisc.bottom - AppSizes.barDisc,
      );
      _start = from.discPosition - end;
      _caseEdge = from.position.dx + AppSizes.cover - end.dx;
    }
    _animation.duration = Duration(milliseconds: _start == null ? 420 : 950);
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

  Widget _fly(Offset start, Widget child) {
    double part(double from, double to, Curve curve) =>
        Interval(from, to, curve: curve).transform(_animation.value);
    final out = part(0, _out, Curves.easeInOut);
    final outside = _caseEdge + 8;
    final x = start.dx + (outside - start.dx) * out;
    const bigger = DiscCase.discSize / AppSizes.barDisc;
    // Goes down faster than to the left, so it draws a curve
    return ClipRect(
      // Behind the cover until it's out
      clipper: _RightOf(out < 1 ? _caseEdge : double.negativeInfinity),
      child: Transform.translate(
        offset: Offset(
          x * (1 - part(_out, 1, Curves.easeInOutCubic)),
          start.dy * (1 - part(_out, 1, Curves.easeInOut)),
        ),
        child: Transform.scale(
          alignment: .topLeft,
          scale: bigger + (1 - bigger) * part(_out, 1, Curves.easeInOut),
          child: child,
        ),
      ),
    );
  }
}

class _RightOf extends CustomClipper<Rect> {
  const _RightOf(this.edge);

  final double edge;

  @override
  Rect getClip(Size size) => edge.isFinite
      ? Rect.fromLTRB(edge, -1e4, 1e4, 1e4)
      : const Rect.fromLTRB(-1e4, -1e4, 1e4, 1e4);

  @override
  bool shouldReclip(_RightOf oldClipper) => edge != oldClipper.edge;
}
