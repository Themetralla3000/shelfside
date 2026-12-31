import 'dart:async';

import 'package:flutter/widgets.dart';

// Clock for the animations that never stop, like the spinning disc. The cost is
// in redrawing the window, not in each animation: at half the frames and all at
// the same time, having more of them is almost free. Short ones can use a ticker
class SlowClock extends ChangeNotifier {
  SlowClock._();
  static final SlowClock instance = SlowClock._();

  static const _fps = 30;

  final _stopwatch = Stopwatch()..start();
  Timer? _timer;

  Duration get now => _stopwatch.elapsed;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(const Duration(seconds: 1) ~/ _fps, (_) {
      if (WidgetsBinding.instance.framesEnabled) notifyListeners();
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _timer?.cancel();
    _timer = null;
  }
}
