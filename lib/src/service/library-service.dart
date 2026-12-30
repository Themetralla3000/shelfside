import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/album.dart';
import '../domain/track.dart';
import '../application/library_scanner.dart';
import 'playlist-service.dart';

// singleton class for consulting the full library
class LibraryService extends ChangeNotifier {
  LibraryService._();
  static final LibraryService instance = LibraryService._();

  static const _folderKey = 'libraryFolder';

  final _scanner = LibraryScanner();
  final _prefs = SharedPreferencesAsync();
  String? _root;
  List<Album> _albums = const [];

  bool get hasFolder => _root != null;
  List<Album> get albums => _albums;

  // Loads the folder chosen the last time, if it's still there
  Future<void> init() async {
    final saved = await _prefs.getString(_folderKey);
    if (saved != null) await _open(saved);
  }

  Future<void> chooseFolder() async {
    final folder = await getDirectoryPath(initialDirectory: _root);
    if (folder != null && await _open(folder)) {
      await _prefs.setString(_folderKey, folder);
    }
  }

  // Loads albums and playlists. False if the folder cannot be read
  Future<bool> _open(String root) async {
    try {
      final albums = List<Album>.unmodifiable(await _scanner.scan(root));
      PlaylistService.instance.load(root, albums);
      _albums = albums;
    } on FileSystemException catch (e) {
      debugPrint('Cannot load the library: $e');
      return false;
    }
    _root = root;
    notifyListeners();
    return true;
  }

  // Albums matching by title or artist, and tracks matching by title
  (List<Album>, List<Track>) search(String query) {
    final q = _fold(query.trim());
    if (q.isEmpty) return (albums, const []);
    bool matches(String text) => _fold(text).contains(q);
    return (
      [
        for (final a in albums)
          if (matches(a.title) || matches(a.artist)) a,
      ],
      [
        for (final a in albums)
          for (final t in a.tracks)
            if (matches(t.title)) t,
      ],
    );
  }

  static const _accented = 'àáâäãèéêëìíîïòóôöõùúûüñç’';
  static const _plain = "aaaaaeeeeiiiiooooouuuunc'";

  // Lower case without accents, and with a plain apostrophe
  String _fold(String text) => text.toLowerCase().split('').map((c) {
    final i = _accented.indexOf(c);
    return i == -1 ? c : _plain[i];
  }).join();
}
