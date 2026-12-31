import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'kit/slow_clock.dart';

// A CD that spins under a fixed light. Without an image it's a plain silver one
class Disc extends StatefulWidget {
  const Disc({
    super.key,
    this.imagePath,
    required this.size,
    required this.spinning,
  });

  final String? imagePath;
  final double size;
  final bool spinning;

  @override
  State<Disc> createState() => _DiscState();
}

class _DiscState extends State<Disc> {
  static const _fullSpeed = 20 / 60; // Turns per second

  final _clock = SlowClock.instance;
  final _turns = ValueNotifier(0.0);
  double _speed = 0;
  Duration? _last; // Null while stopped

  // The plain disc looks the same at any angle
  bool get _shouldSpin =>
      widget.spinning &&
      widget.imagePath != null &&
      !MediaQuery.disableAnimationsOf(context);

  void _tick() {
    final now = _clock.now;
    final dt = (now - _last!).inMicroseconds / 1e6;
    _last = now;
    final target = _shouldSpin ? _fullSpeed : 0.0;
    // Spins up fast, slows down with more inertia
    _speed +=
        (target - _speed) * (1 - math.exp(-dt / (_shouldSpin ? 0.5 : 0.9)));
    _turns.value = (_turns.value + _speed * dt) % 1;
    if (!_shouldSpin && _speed < 0.002) _stop();
  }

  void _wake() {
    if (!_shouldSpin || _last != null) return;
    _last = _clock.now;
    _clock.addListener(_tick);
  }

  void _stop() {
    _last = null;
    _clock.removeListener(_tick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _wake();
  }

  @override
  void didUpdateWidget(Disc oldWidget) {
    super.didUpdateWidget(oldWidget);
    _wake();
  }

  @override
  void dispose() {
    _stop();
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = widget.imagePath;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(
          painter: image == null ? const _RingPainter(_silver) : null,
          foregroundPainter: const _RingPainter(_light),
          child: image == null
              ? null
              : ValueListenableBuilder(
                  valueListenable: _turns,
                  builder: (context, turns, child) => Transform.rotate(
                    angle: turns * 2 * math.pi,
                    child: child,
                  ),
                  child: Image.file(
                    File(image),
                    cacheWidth:
                        (widget.size * MediaQuery.devicePixelRatioOf(context))
                            .round(),
                    gaplessPlayback: true,
                  ),
                ),
        ),
      ),
    );
  }
}

const _silver = LinearGradient(colors: [Color(0xFFC9CBCE), Color(0xFFC9CBCE)]);

// Two opposite reflections
const _light = SweepGradient(
  transform: GradientRotation(-70 * math.pi / 180),
  colors: [
    Color(0x00FFFFFF),
    Color(0x57FFFFFF),
    Color(0x00FFFFFF),
    Color(0x00FFFFFF),
    Color(0x42FFFFFF),
    Color(0x00FFFFFF),
  ],
  stops: [0, 22 / 360, 48 / 360, 180 / 360, 204 / 360, 230 / 360],
);

// Fills the disc shape, leaving the center hole empty
class _RingPainter extends CustomPainter {
  const _RingPainter(this.gradient);

  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(
      Path()
        ..fillType = .evenOdd
        ..addOval(rect)
        ..addOval(
          Rect.fromCircle(center: rect.center, radius: size.width * 0.0625),
        ),
      Paint()..shader = gradient.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      gradient != oldDelegate.gradient;
}
