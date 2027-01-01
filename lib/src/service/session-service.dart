import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/loop_mode.dart';
import 'library-service.dart';
import 'player-service.dart';

// Remembers the queue, position, volume, loop mode and radio across starts
class SessionService {
  SessionService._();
  static final SessionService instance = SessionService._();

  static const _key = 'session';

  final _prefs = SharedPreferencesAsync();
  final _player = PlayerService.instance;
  String? _saved;

  // The library must be loaded before
  Future<void> init() async {
    _saved = await _prefs.getString(_key);
    if (_saved != null) await _restore(jsonDecode(_saved!));
    // Saved on exit, and periodically in case it doesn't close cleanly
    Timer.periodic(const Duration(seconds: 5), (_) => _save());
    AppLifecycleListener(
      onExitRequested: () async {
        await _save();
        return .exit;
      },
    );
  }

  Future<void> _restore(Map<String, dynamic> session) async {
    await _player.setVolume(session['volume']);
    await _player.setLoopMode(LoopMode.values.byName(session['loop']));

    final byPath = {
      for (final a in LibraryService.instance.albums)
        for (final t in a.tracks) t.path: t,
    };
    final paths = session['queue'] as List;
    // Tracks no longer in the library are skipped
    final queue = [
      for (final (i, path) in paths.indexed)
        if (byPath[path] case final track?) (i, track),
    ];
    if (queue.isEmpty) return;
    final index = queue.indexWhere((e) => e.$1 == session['index']);
    await _player.restore(
      [for (final (_, track) in queue) track],
      index == -1 ? 0 : index,
      Duration(milliseconds: index == -1 ? 0 : session['position']),
    );
    _player.radio.value = session['radio'] ?? false;
  }

  Future<void> _save() async {
    // Keeps the last session if the library could not be opened
    if (!LibraryService.instance.hasFolder) return;
    final (tracks, index) = _player.queue;
    final session = jsonEncode({
      'queue': [for (final t in tracks) t.path],
      'index': index,
      'position': _player.currentPosition.inMilliseconds,
      'volume': _player.volume,
      'loop': _player.loopMode.name,
      'radio': _player.radio.value,
    });
    if (session == _saved) return;
    _saved = session;
    await _prefs.setString(_key, session);
  }
}
