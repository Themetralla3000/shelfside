import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/album.dart';
import '../domain/album_sort.dart';
import '../domain/track.dart';
import '../application/album_writer.dart';
import '../application/library_scanner.dart';
import '../domain/album_edit.dart';
import 'history-service.dart';
import 'playlist-service.dart';

// singleton class for consulting the full library
class LibraryService extends ChangeNotifier {
  LibraryService._();
  static final LibraryService instance = LibraryService._();

  static const _folderKey = 'libraryFolder', _sortKey = 'albumSort';

  final _prefs = SharedPreferencesAsync();
  String? _root;
  List<Album> _albums = [];
  Map<String, Album> _byTrack = {}; // By track path
  AlbumSort _sort = .artist;

  bool get hasFolder => _root != null;
  List<Album> get albums => _albums;
  AlbumSort get sort => _sort;

  // Loads the folder chosen the last time, if it's still there
  Future<void> init() async {
    final sort = await _prefs.getString(_sortKey);
    _sort = AlbumSort.values.asNameMap()[sort] ?? _sort;
    final saved = await _prefs.getString(_folderKey);
    if (saved != null) await _open(saved);
  }

  // Null if cancelled. Android needs a permission to read the folders, and to
  // write the playlists in them
  Future<String?> pickFolder() async {
    if (Platform.isAndroid &&
        !await Permission.manageExternalStorage.request().isGranted) {
      return null;
    }
    return getDirectoryPath(initialDirectory: _root);
  }

  Future<void> chooseFolder() async {
    final folder = await pickFolder();
    if (folder != null && await _open(folder)) {
      await _prefs.setString(_folderKey, folder);
    }
  }

  Future<void> refresh() => _open(_root!);

  // The albums of a folder, without adding them
  Future<List<Album>> read(String folder) async {
    final cache = await getApplicationCacheDirectory();
    return LibraryScanner(p.join(cache.path, 'covers')).scan(folder);
  }

  bool contains(Album album) => p.isWithin(_root!, album.path);

  // Adds the album if it isn't in the library. Returns it with the changes
  Future<Album?> save(
    Album album,
    AlbumEdit edit,
    void Function(String progress) onProgress,
  ) async {
    final path = await AlbumWriter(_root!).save(album, edit, onProgress);
    await refresh();
    return albums.where((a) => a.path == path).firstOrNull;
  }

  // Loads albums and playlists. False if the folder cannot be read
  Future<bool> _open(String root) async {
    try {
      final albums = await read(root)
        ..sort(_compare);
      PlaylistService.instance.load(root, albums);
      HistoryService.instance.load(root, albums);
      _albums = albums;
      _byTrack = {
        for (final a in albums)
          for (final t in a.tracks) t.path: a,
      };
    } on FileSystemException catch (e) {
      debugPrint('Cannot load the library: $e');
      return false;
    }
    _root = root;
    notifyListeners();
    return true;
  }

  // Null if the track is not from this library
  Album? albumOf(Track track) => _byTrack[track.path];

  Future<void> setSort(AlbumSort sort) {
    _sort = sort;
    _albums.sort(_compare);
    return _prefs.setString(_sortKey, sort.name);
  }

  int _compare(Album a, Album b) {
    final byArtist = _fold(a.artist).compareTo(_fold(b.artist));
    final byYear = (a.year ?? 0).compareTo(b.year ?? 0);
    return switch (_sort) {
      .artist => byArtist != 0 ? byArtist : byYear,
      .year => byYear != 0 ? -byYear : byArtist, // Newest first
      .added => b.added.compareTo(a.added),
    };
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
