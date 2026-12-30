import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

import '../domain/album.dart';
import '../domain/saved_playlist.dart';
import '../domain/track.dart';

// Playlists are .m3u8 files inside the library, with paths relative to them
class PlaylistService extends ChangeNotifier {
  PlaylistService._();
  static final PlaylistService instance = PlaylistService._();

  late Directory _dir;
  final List<SavedPlaylist> _playlists = [];

  List<SavedPlaylist> get playlists => List.unmodifiable(_playlists);

  void load(String root, List<Album> albums) {
    _dir = Directory(p.join(root, 'playlists'));
    _playlists.clear();
    if (_dir.existsSync()) {
      final byPath = {
        for (final a in albums)
          for (final t in a.tracks) t.path: t,
      };
      for (final f in _dir.listSync().whereType<File>()) {
        if (p.extension(f.path) == '.m3u8') _playlists.add(_read(f, byPath));
      }
      _playlists.sort((a, b) => a.name.compareTo(b.name));
    }
    notifyListeners();
  }

  // Returns the existing playlist if the name is already taken
  SavedPlaylist create(String name) {
    final fileName = name.trim().replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');
    final path = p.join(_dir.path, '$fileName.m3u8');
    for (final playlist in _playlists) {
      if (playlist.path == path) return playlist;
    }
    final playlist = SavedPlaylist(path: path, name: fileName, tracks: []);
    _playlists.add(playlist);
    _save(playlist);
    return playlist;
  }

  void delete(SavedPlaylist playlist) {
    File(playlist.path).deleteSync();
    _playlists.remove(playlist);
    notifyListeners();
  }

  void add(SavedPlaylist playlist, Track track) {
    playlist.tracks.add(track);
    _save(playlist);
  }

  void remove(SavedPlaylist playlist, int index) {
    playlist.tracks.removeAt(index);
    _save(playlist);
  }

  // [to] is the final position
  void move(SavedPlaylist playlist, int from, int to) {
    playlist.tracks.insert(to, playlist.tracks.removeAt(from));
    _save(playlist);
  }

  SavedPlaylist _read(File file, Map<String, Track> byPath) => SavedPlaylist(
    path: file.path,
    name: p.basenameWithoutExtension(file.path),
    tracks: [
      for (final line in file.readAsLinesSync())
        if (line.isNotEmpty && !line.startsWith('#'))
          ?byPath[p.normalize(p.join(_dir.path, line))],
    ],
  );

  void _save(SavedPlaylist playlist) {
    _dir.createSync();
    File(playlist.path).writeAsStringSync(
      [
        '#EXTM3U',
        for (final t in playlist.tracks) p.relative(t.path, from: _dir.path),
        '',
      ].join('\n'),
    );
    notifyListeners();
  }
}
