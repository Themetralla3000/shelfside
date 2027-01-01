import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

import '../domain/track.dart';
import '../domain/album.dart';
import 'album_writer.dart';

typedef _Song = (File file, AudioMetadata? tags);

// Finds the albums of a folder, however it's organised. Tags win, folder and
// file names are the fallback
class LibraryScanner {
  const LibraryScanner(this.cache);

  final String cache; // Folder for the covers found inside the tracks

  static const _audio = {
    ...{'.flac', '.mp3', '.m4a', '.ogg', '.opus'},
    ...{'.wav', '.aif', '.aiff', '.ape'},
  };
  static const _images = {'.jpg', '.jpeg', '.png', '.webp'};

  static const _coverNames = ['cover', 'folder', 'front', 'album', 'albumart'];
  static const _backNames = ['back', 'back cover', 'backcover'];
  static const _discNames = ['disc', 'disk', 'cd', 'cdart', 'discart'];
  static final _scansFolder = RegExp(
    r'^(scans?|art|artwork|booklet|covers?|images)$',
    caseSensitive: false,
  );

  // "01 - Title", "01. Title", "01 Title" or "1-01 - Title" (disc-track)
  static final _trackName = RegExp(
    r'^(?:(\d{1,2})[-.])?(\d{1,3})(?:\s*[-._)]\s*|\s+)(.+)$',
  );
  // "CD1", "Disc 2"
  static final _discFolder = RegExp(
    r'^(?:cd|dis[ck])[\s_-]*(\d+)\b',
    caseSensitive: false,
  );
  // "Album (Disc 2)"
  static final _discSuffix = RegExp(
    r'\s*[\[(](?:cd|dis[ck])\s*\d+[\])]$',
    caseSensitive: false,
  );
  // "Album (1994)", also with more notes behind, like "[FLAC]"
  static final _yearAfter = RegExp(
    r'^(.+?)\s*[\[(](\d{4})[\])](?:\s*[\[(].*)?$',
  );
  // "1994 - Album"
  static final _yearBefore = RegExp(r'^[\[(]?(\d{4})[\])]?\s*-\s*(.+)$');

  // "Album [FLAC]"
  static final _notes = RegExp(r'\s*\[[^\]]*\]$');

  // Apart from the UI, which would freeze with a big library
  Future<List<Album>> scan(String root) => Isolate.run(() => _scan(root));

  Future<List<Album>> _scan(String root) async {
    final byDir = <String, List<File>>{};
    final files = Directory(root)
        .list(recursive: true)
        // A folder that cannot be read doesn't stop the scan
        .handleError(
          (_) {},
          test: (e) => e is FileSystemException && e.path != root,
        );
    await for (final f in files) {
      if (f is! File || !_audio.contains(_extension(f.path))) continue;
      // Hidden folders keep old versions and deleted files
      if (p.split(p.relative(f.path, from: root)).any(_isHidden)) continue;
      var dir = p.dirname(f.path);
      // The discs of an album go together
      if (dir != root && _discOf(dir) != null) dir = p.dirname(dir);
      byDir.putIfAbsent(dir, () => []).add(f);
    }
    return [for (final d in byDir.entries) ..._albumsIn(root, d.key, d.value)];
  }

  // Usually one, but a folder can have loose tracks from many
  Iterable<Album> _albumsIn(String root, String dir, List<File> files) {
    final byTitle = <String?, List<_Song>>{};
    for (final file in files) {
      final tags = _readTags(file);
      final title = _albumTitle(tags)?.toLowerCase();
      byTitle.putIfAbsent(title, () => []).add((file, tags));
    }
    // Tracks without tags belong to the only album there is
    if (byTitle.length == 2 && byTitle.containsKey(null)) {
      final untagged = byTitle.remove(null)!;
      byTitle.values.single.addAll(untagged);
    }
    final single = byTitle.length == 1;
    return [
      for (final MapEntry(key: title, value: songs) in byTitle.entries)
        _buildAlbum(
          root,
          dir,
          songs,
          // Only needs to be unique
          path: single ? dir : p.join(dir, title ?? ''),
          images: single ? _imagesIn(dir) : const [],
          edit: single ? _readEdit(dir) : null,
        ),
    ];
  }

  Album _buildAlbum(
    String root,
    String dir,
    List<_Song> songs, {
    required String path,
    required List<String> images,
    Map<String, dynamic>? edit,
  }) {
    final (folderArtist, folderTitle, folderYear) = _parseFolder(root, dir);
    final allTags = songs.map((s) => s.$2).nonNulls;
    final artist =
        edit?['artist'] ??
        allTags.map((t) => _text(t.albumArtist)).nonNulls.firstOrNull ??
        folderArtist ??
        _commonArtist(allTags) ??
        'Unknown';

    final top = images.where((i) => p.dirname(i) == dir).toList();
    String? edited(String? path) =>
        path == null ? null : _existing(p.join(dir, path));
    final coverPath = edit != null
        ? edited(edit['cover'])
        : _named(top, _coverNames) ??
              _containing(images, 'front') ??
              _containing(top, 'cover') ??
              (top.length == 1 ? top.single : null) ??
              _embeddedCover(songs.first.$1);
    final discPath = edit != null
        ? edited(edit['disc'])
        : _named(top, _discNames);

    final tracks = [
      for (final (file, tags) in songs)
        _buildTrack(file, tags, artist, coverPath, discPath),
    ];
    tracks.sort((a, b) {
      final byDisc = a.disc.compareTo(b.disc);
      if (byDisc != 0) return byDisc;
      final byNumber = a.number.compareTo(b.number);
      return byNumber != 0 ? byNumber : a.path.compareTo(b.path);
    });

    return Album(
      path: path,
      title:
          edit?['title'] ??
          allTags.map(_albumTitle).nonNulls.firstOrNull ??
          folderTitle,
      artist: artist,
      // The folder has the original year, the DATE tag is the edition's.
      // The MP3 parser returns year 0 when there is none
      year: edit != null
          ? edit['year']
          : folderYear ??
                allTags
                    .map((t) => t.year?.year)
                    .nonNulls
                    .where((y) => y > 0)
                    .firstOrNull,
      coverPath: coverPath,
      backPath: edit != null
          ? edited(edit['back'])
          : _named(top, _backNames) ?? _containing(images, 'back'),
      booklet: edit != null
          ? [for (final page in edit['booklet']) ?edited(page)]
          : _booklet(images),
      // The folder date also changes when a cover or a scan is added
      added: songs.first.$1.lastModifiedSync(),
      tracks: tracks,
    );
  }

  Track _buildTrack(
    File file,
    AudioMetadata? tags,
    String artist,
    String? coverPath,
    String? discPath,
  ) {
    final name = _stem(file.path);
    final parts = _trackName.firstMatch(name);
    final disc = parts?.group(1) ?? _discOf(p.dirname(file.path)) ?? '1';
    return Track(
      path: file.path,
      title: _text(tags?.title) ?? parts?.group(3) ?? name,
      artist: _text(tags?.artist) ?? artist,
      number: tags?.trackNumber ?? int.parse(parts?.group(2) ?? '0'),
      disc: tags?.discNumber ?? int.parse(disc),
      duration: tags?.duration ?? Duration.zero,
      coverPath: coverPath,
      discPath: discPath,
    );
  }

  // "Artist - Album (1994)", "Artist/1994 - Album"...
  (String? artist, String title, int? year) _parseFolder(
    String root,
    String dir,
  ) {
    var title = p.basename(dir);
    String? artist;
    int? year;
    void takeYear() {
      if (_yearBefore.firstMatch(title) case final match?) {
        year ??= int.parse(match.group(1)!);
        title = match.group(2)!;
      } else if (_yearAfter.firstMatch(title) case final match?) {
        title = match.group(1)!;
        year ??= int.parse(match.group(2)!);
      }
    }

    takeYear();
    final separator = title.indexOf(' - ');
    if (separator != -1) {
      artist = title.substring(0, separator);
      title = title.substring(separator + 3);
      takeYear();
    } else if (dir != root && p.dirname(dir) != root) {
      artist = p.basename(p.dirname(dir));
    }
    return (artist, title.replaceFirst(_notes, ''), year);
  }

  // The one in more than half of the tracks, as some have guests
  String? _commonArtist(Iterable<AudioMetadata> tags) {
    final artists = tags.map((t) => _text(t.artist)).nonNulls.toList();
    if (artists.isEmpty) return null;
    for (final artist in artists.toSet()) {
      if (artists.where((a) => a == artist).length * 2 > artists.length) {
        return artist;
      }
    }
    return 'Various artists';
  }

  // Those next to the tracks and in the folders for scans
  List<String> _imagesIn(String dir) {
    try {
      final entries = Directory(dir).listSync();
      return [
        for (final e in entries)
          if (e is File)
            e.path
          else if (e is Directory && _scansFolder.hasMatch(p.basename(e.path)))
            for (final scan in e.listSync().whereType<File>()) scan.path,
      ].where((path) => _images.contains(_extension(path))).toList()..sort();
    } on FileSystemException {
      return const [];
    }
  }

  String? _named(List<String> images, List<String> names) {
    for (final name in names) {
      for (final path in images) {
        if (_stem(path).toLowerCase() == name) return path;
      }
    }
    return null;
  }

  String? _containing(List<String> images, String text) => images
      .where((path) => _stem(path).toLowerCase().contains(text))
      .firstOrNull;

  // The pages, like "03-Booklet.jpg" or "edition-US-03-Booklet.jpg", or a
  // whole folder of them
  List<String> _booklet(List<String> images) {
    final all = [
      for (final path in images)
        if (_stem(path).toLowerCase().contains('booklet') ||
            p.basename(p.dirname(path)).toLowerCase() == 'booklet')
          path,
    ];
    // Raw scans repeat the edited ones
    final edited = all.where((path) => !path.contains('Raw')).toList();
    final pages = edited.isEmpty ? all : edited;
    // With several editions, only the first one
    String edition(String path) =>
        p.basename(path).split(RegExp(r'\d\d-')).first;
    final named = pages.where((path) => path.contains(RegExp(r'\d\d-')));
    if (named.length != pages.length) return pages;
    return [
      for (final path in pages)
        if (edition(path) == edition(pages.first)) path,
    ];
  }

  // The changes made in the app win over everything
  Map<String, dynamic>? _readEdit(String dir) {
    try {
      return jsonDecode(
        File(p.join(dir, AlbumWriter.fileName)).readAsStringSync(),
      );
    } catch (_) {
      return null;
    }
  }

  String? _existing(String path) => File(path).existsSync() ? path : null;

  // Saved as a file, like the rest of the covers
  String? _embeddedCover(File track) {
    final id = '${track.path}\n${track.lastModifiedSync()}';
    final file = File(p.join(cache, '${md5.convert(utf8.encode(id))}'));
    if (file.existsSync()) return file.path;
    final pictures = _readTags(track, images: true)?.pictures ?? const [];
    if (pictures.isEmpty) return null;
    final front = pictures.where((i) => i.pictureType == .coverFront);
    file.createSync(recursive: true);
    file.writeAsBytesSync((front.firstOrNull ?? pictures.first).bytes);
    return file.path;
  }

  // Null if the file cannot be parsed, so one bad file doesn't stop the scan
  AudioMetadata? _readTags(File file, {bool images = false}) {
    try {
      return readMetadata(file, getImage: images);
    } catch (_) {
      return null;
    }
  }

  String? _albumTitle(AudioMetadata? tags) =>
      _text(_text(tags?.album)?.replaceFirst(_discSuffix, ''));

  String? _discOf(String dir) =>
      _discFolder.firstMatch(p.basename(dir))?.group(1);

  bool _isHidden(String name) => name.startsWith('.');
  String _extension(String path) => p.extension(path).toLowerCase();
  String _stem(String path) => p.basenameWithoutExtension(path);

  String? _text(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();
}
