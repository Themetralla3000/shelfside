import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../domain/player_style.dart';
import '../service/player-style-service.dart';
import 'bar_disc.dart';
import 'kit/theme.dart';
import 'navigation.dart';
import 'player_view.dart';

// Over the whole window: the playing disc, and the full view when it's open.
// It's always the same disc, which moves between its places
class PlayerLayer extends StatefulWidget {
  const PlayerLayer({super.key});

  @override
  State<PlayerLayer> createState() => _PlayerLayerState();
}

class _PlayerLayerState extends State<PlayerLayer> {
  final _style = PlayerStyleService.instance;
  bool _quiet = false; // Hides the controls until the mouse moves
  Timer? _timer;
  Size? _window;

  @override
  void initState() {
    super.initState();
    playerOpen.addListener(_wake);
  }

  @override
  void dispose() {
    playerOpen.removeListener(_wake);
    _timer?.cancel();
    super.dispose();
  }

  void _wake() {
    if (_quiet) setState(() => _quiet = false);
    _timer?.cancel();
    // Without a mouse nothing would show that they are still there
    if (!playerOpen.value || Platform.isAndroid) return;
    _timer = Timer(
      const Duration(seconds: 4),
      () => setState(() => _quiet = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final window = MediaQuery.sizeOf(context);
    final resized = window != _window;
    _window = window;
    final still = MediaQuery.disableAnimationsOf(context);
    return MouseRegion(
      // Only over the disc while the view is closed
      hitTestBehavior: .deferToChild,
      onHover: (_) => _wake(),
      child: ListenableBuilder(
        listenable: Listenable.merge([playerOpen, _style]),
        builder: (context, _) {
          final open = playerOpen.value, style = _style.value;
          final layout = PlayerLayout(window, style);
          final hidden = open && style == .cover;
          return Stack(
            children: [
              // Apart from the view, so the page below doesn't show through when
              // the style changes
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: still ? 0 : 400),
                  child: open
                      ? const ColoredBox(
                          color: AppColors.background,
                          child: SizedBox.expand(),
                        )
                      : null,
                ),
              ),
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: still ? 0 : 400),
                  child: open
                      ? PlayerView(
                          key: ValueKey(style),
                          layout: layout,
                          style: style,
                          quiet: _quiet,
                        )
                      : null,
                ),
              ),
              TweenAnimationBuilder(
                tween: RectTween(
                  end: open ? layout.disc : BarDisc.placeIn(window),
                ),
                duration: Duration(milliseconds: still || resized ? 0 : 550),
                curve: Curves.easeInOutCubic,
                builder: (context, rect, child) => Positioned.fromRect(
                  rect: rect!,
                  child: FittedBox(child: child),
                ),
                child: IgnorePointer(
                  ignoring: hidden,
                  child: AnimatedOpacity(
                    opacity: hidden ? 0 : 1,
                    duration: Duration(milliseconds: still ? 0 : 400),
                    child: BarDisc(hidden: hidden),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Where the disc and the covers go in the full view
class PlayerLayout {
  PlayerLayout(Size window, PlayerStyle style)
    : portrait =
          window.width < AppSizes.narrow && window.height > window.width {
    if (portrait) {
      final width = window.width - 48;
      final side = style == .openCase
          ? width / 2
          : math.max(160.0, math.min(width, window.height - 430));
      cover = Rect.fromLTWH(
        style == .openCase ? 24 : (window.width - side) / 2,
        64,
        side,
        side,
      );
      disc = style == .openCase
          ? cover.shift(Offset(side, 0)).deflate(side * 0.03)
          : cover;
    } else if (style == .openCase) {
      final side = math.max(
        180.0,
        math.min((window.width - 147) / 2, window.height - 260),
      );
      cover = Rect.fromLTWH(
        window.width / 2 - side,
        math.max(56, (window.height - side - 130) / 2),
        side,
        side,
      );
      disc = cover.shift(Offset(side, 0)).deflate(side * 0.03);
    } else {
      final side = math.max(
        200.0,
        math.min(window.width * 0.42, window.height - 130),
      );
      disc = cover = Rect.fromLTWH(72, (window.height - side) / 2, side, side);
    }
  }

  final bool portrait; // With everything else below, instead of at the side
  late final Rect disc, cover;
}
