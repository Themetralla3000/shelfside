import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../application/cover_colors.dart';
import '../service/player-service.dart';
import 'kit/theme.dart';
import 'navigation.dart';

// Colors the app after the cover of the open album, or else the playing one
class CoverTheme extends StatefulWidget {
  const CoverTheme({super.key, required this.child});

  final Widget child;

  @override
  State<CoverTheme> createState() => _CoverThemeState();
}

class _CoverThemeState extends State<CoverTheme> {
  final _player = PlayerService.instance;
  final _cache = <String, AppColors>{}; // By cover path
  late final StreamSubscription<void> _subscription;
  AppColors _colors = .neutral;

  String? get _cover {
    final album = openedAlbum.value;
    return album == null ? _player.current?.coverPath : album.coverPath;
  }

  @override
  void initState() {
    super.initState();
    _subscription = _player.currentTrack.listen((_) => _update());
    openedAlbum.addListener(_update);
    _update();
  }

  @override
  void dispose() {
    _subscription.cancel();
    openedAlbum.removeListener(_update);
    super.dispose();
  }

  Future<void> _update() async {
    final cover = _cover;
    final colors = cover == null
        ? AppColors.neutral
        : _cache[cover] ??= _toColors(await readCoverHue(cover));
    // Another cover may have been chosen in the meantime
    if (mounted && cover == _cover) setState(() => _colors = colors);
  }

  AppColors _toColors(CoverHue? cover) {
    if (cover == null) return .neutral;
    Color color(double lightness, double maxChroma) => oklch(
      lightness,
      math.min(cover.chroma, maxChroma) * cover.weight,
      cover.hue,
    );
    return AppColors(
      background: color(0.215, 0.035),
      surface: color(0.265, 0.04),
      highlight: color(0.34, 0.05),
      muted: color(0.8, 0.035),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: _ColorsTween(end: _colors),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 700),
      curve: Curves.ease,
      builder: (context, colors, child) =>
          AppTheme(colors: colors, child: child!),
      child: widget.child,
    );
  }
}

class _ColorsTween extends Tween<AppColors> {
  _ColorsTween({super.end});

  @override
  AppColors lerp(double t) => AppColors.lerp(begin!, end!, t);
}
