import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../domain/album.dart';
import '../domain/track.dart';
import 'player-service.dart';

// Every play is a line of history.tsv, inside the library: date, tab and path
class HistoryService extends ChangeNotifier {
  HistoryService._() {
    _player.position.listen(_onPosition);
  }
  static final HistoryService instance = HistoryService._();

  final _player = PlayerService.instance;

  late String _root;
  List<Album> _albums = const [];
  final _plays = <String, int>{}; // By track path
  final _lastPlayed = <String, DateTime>{}; // By track path

  Track? _track;
  Duration _position = Duration.zero, _heard = Duration.zero;
  bool _counted = false;

  File get _file => File(p.join(_root, 'history.tsv'));

  int playsOf(Track track) => _plays[track.path] ?? 0;

  List<Track> get mostPlayed {
    final played = [
      for (final a in _albums)
        for (final t in a.tracks)
          if (playsOf(t) > 0) t,
    ]..sort((a, b) => playsOf(b).compareTo(playsOf(a)));
    return played.take(20).toList();
  }

  // Not played in the last month, starting with the never played ones
  List<Album> get forgotten {
    final limit = DateTime.now().subtract(const Duration(days: 30));
    DateTime last(Album a) => a.tracks
        .map((t) => _lastPlayed[t.path] ?? DateTime(0))
        .reduce((a, b) => a.isAfter(b) ? a : b);
    return _albums.where((a) => last(a).isBefore(limit)).toList()
      ..sort((a, b) => last(a).compareTo(last(b)));
  }

  void load(String root, List<Album> albums) {
    _root = root;
    _albums = albums;
    _plays.clear();
    _lastPlayed.clear();
    if (_file.existsSync()) {
      for (final line in _file.readAsLinesSync()) {
        final [date, ...path] = line.split('\t');
        final time = DateTime.tryParse(date);
        if (time != null) _add(time, p.join(root, path.join('\t')));
      }
    }
    notifyListeners();
  }

  void _add(DateTime time, String path) {
    _plays.update(path, (n) => n + 1, ifAbsent: () => 1);
    _lastPlayed[path] = time;
  }

  // Counts a play after hearing half of the track, or 4 minutes
  void _onPosition(Duration position) {
    final track = _player.current;
    final step = position - _position;
    _position = position;
    // Another track, or the same one from the beginning
    if (track != _track || (step.isNegative && position.inSeconds == 0)) {
      _track = track;
      _heard = Duration.zero;
      _counted = false;
      return;
    }
    if (track == null || _counted) return;
    // Bigger steps are seeks
    if (!step.isNegative && step.inSeconds < 2) _heard += step;
    if (_heard < track.duration ~/ 2 && _heard.inMinutes < 4) return;

    _counted = true;
    if (!p.isWithin(_root, track.path)) return; // From a previous library
    final now = DateTime.now();
    _file.writeAsStringSync(
      '${now.toIso8601String()}\t${p.relative(track.path, from: _root)}\n',
      mode: .append,
    );
    _add(now, track.path);
    notifyListeners();
  }
}
