import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

// The main hue of a cover, in OKLCH
typedef CoverHue = ({double hue, double chroma, double weight});

// Null if the image cannot be read
Future<CoverHue?> readCoverHue(String path) async {
  const size = 96;
  final ByteData data;
  try {
    final codec = await instantiateImageCodec(
      await File(path).readAsBytes(),
      targetWidth: size,
      targetHeight: size,
    );
    final image = (await codec.getNextFrame()).image;
    data = (await image.toByteData())!;
    image.dispose();
    codec.dispose();
  } catch (_) {
    return null;
  }

  const bins = 72;
  final histogram = List.filled(bins, 0.0);
  final pixels = <(double hue, double chroma)>[]; // Only the colored ones
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    final (hue, chroma) = _hueAndChroma(
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
    if (chroma <= 0.035) continue;
    pixels.add((hue, chroma));
    histogram[((hue / (2 * math.pi) + 0.5) * bins).floor() % bins] += chroma;
  }

  // Similar hues add up
  double score(int i) =>
      histogram[i] +
      0.8 * (histogram[(i + 1) % bins] + histogram[(i - 1) % bins]) +
      0.4 * (histogram[(i + 2) % bins] + histogram[(i - 2) % bins]);
  var best = 0;
  for (var i = 1; i < bins; i++) {
    if (score(i) > score(best)) best = i;
  }
  final hue = ((best + 0.5) / bins - 0.5) * 2 * math.pi;

  final near = [
    for (final (h, chroma) in pixels)
      if (math.cos(h - hue) > math.cos(0.45)) chroma,
  ]..sort();
  final share = near.length / (size * size);
  if (share <= 0.02) return (hue: hue, chroma: 0.0, weight: 0.0);

  final degrees = hue * 180 / math.pi;
  return (
    hue: hue,
    chroma: near[(near.length * 0.7).floor()],
    // Little color on the cover, little color on the app. Dark yellow is muddy
    weight:
        math.min(1.0, share / 0.18) *
        (degrees > 75 && degrees < 125 ? 0.45 : 1),
  );
}

(double hue, double chroma) _hueAndChroma(int red, int green, int blue) {
  double linear(int value) {
    final c = value / 255;
    return c <= 0.04045
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  double cbrt(double x) => math.pow(x, 1 / 3).toDouble();
  final r = linear(red), g = linear(green), b = linear(blue);
  final l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  final labA = 1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s;
  final labB = 0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s;
  return (math.atan2(labB, labA), math.sqrt(labA * labA + labB * labB));
}

// The chroma is reduced until the color fits in sRGB
Color oklch(double lightness, double chroma, double hue) {
  while (true) {
    final a = chroma * math.cos(hue), b = chroma * math.sin(hue);
    final l = math.pow(lightness + 0.3963377774 * a + 0.2158037573 * b, 3);
    final m = math.pow(lightness - 0.1055613458 * a - 0.0638541728 * b, 3);
    final s = math.pow(lightness - 0.0894841775 * a - 1.291485548 * b, 3);
    final rgb = [
      4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
      -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
      -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
    ];
    if (rgb.every((c) => c > -1e-4 && c < 1.0001)) {
      final [red, green, blue] = [
        for (final c in rgb)
          c <= 0.0031308
              ? 12.92 * math.max(0, c)
              : 1.055 * math.pow(c, 1 / 2.4) - 0.055,
      ];
      return Color.from(alpha: 1, red: red, green: green, blue: blue);
    }
    chroma *= 0.95;
  }
}
