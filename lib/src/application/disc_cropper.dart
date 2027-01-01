import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart';

// Cuts the disc out of its scan: round, centered and with an empty hole.
// Null if no disc is found
Future<Uint8List?> cropDisc(Uint8List scan) => Isolate.run(() => _crop(scan));

const _width = 500; // Of the copy where the disc is searched
const _angles = 360;
const _minimumScore = 12.0;

Uint8List? _crop(Uint8List scan) {
  final decoded = decodeImage(scan);
  if (decoded == null) return null;
  // Over white, in case it's transparent
  final source = compositeImage(
    Image(width: decoded.width, height: decoded.height)
      ..clear(ColorRgb8(255, 255, 255)),
    decoded,
  );
  final small = gaussianBlur(
    grayscale(
      copyResize(source, width: _width, interpolation: Interpolation.average),
    ),
    radius: 1,
  );
  final height = small.height;
  final pixels = [for (final pixel in small) pixel.r.toDouble()];
  final cos = [
    for (var i = 0; i < _angles; i++) math.cos(2 * math.pi * i / _angles),
  ];
  final sin = [
    for (var i = 0; i < _angles; i++) math.sin(2 * math.pi * i / _angles),
  ];
  double at(double x, double y) =>
      pixels[y.round().clamp(0, height - 1) * _width +
          x.round().clamp(0, _width - 1)];

  // The edge of the disc is dark, and the background of the scan is light
  double score(double x, double y, double r) {
    var total = 0.0;
    for (var i = 0; i < _angles; i++) {
      final step =
          at(x + (r + 2) * cos[i], y + (r + 2) * sin[i]) -
          at(x + (r - 2) * cos[i], y + (r - 2) * sin[i]);
      total += math.min(step, 60);
    }
    return total / _angles;
  }

  var best = (score: double.negativeInfinity, x: 0.0, y: 0.0, r: 0.0);
  void search(
    (double, double) xs,
    (double, double) ys,
    (double, double) rs, {
    required double step,
    double? radiusStep,
  }) {
    for (var x = xs.$1; x <= xs.$2; x += step) {
      for (var y = ys.$1; y <= ys.$2; y += step) {
        for (var r = rs.$1; r <= rs.$2; r += radiusStep ?? step) {
          final s = score(x, y, r);
          if (s > best.score) best = (score: s, x: x, y: y, r: r);
        }
      }
    }
  }

  final middle = height / 2;
  search(
    (235, 265),
    (middle - 15, middle + 15),
    (200, 253),
    step: 3,
    radiusStep: 1,
  );
  for (final step in [1.0, 0.5]) {
    final (score: _, :x, :y, :r) = best;
    final reach = 3 * step;
    search((x - reach, x + reach), (y - reach, y + reach), (
      r - reach,
      r + reach,
    ), step: step);
  }
  if (best.score < _minimumScore) return null;

  final scale = source.width / _width;
  final radius = (best.r - 1.5) * scale;
  final size = math.min(1000, (2 * radius).round());
  final disc = copyResize(
    copyCrop(
      source,
      x: (best.x * scale - radius).round(),
      y: (best.y * scale - radius).round(),
      width: (2 * radius).round(),
      height: (2 * radius).round(),
    ),
    width: size,
    height: size,
    interpolation: Interpolation.average,
  ).convert(numChannels: 4);
  final center = (size - 1) / 2;
  for (final pixel in disc) {
    final dx = pixel.x - center, dy = pixel.y - center;
    final distance = math.sqrt(dx * dx + dy * dy);
    final inside = math.min(size / 2 - distance, distance - size * 0.0625);
    pixel.a = 255 * inside.clamp(0, 1);
  }
  return encodePng(disc);
}
