import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/track.dart';
import '../domain/album.dart';

class LibraryScanner {
  static const _exts = {'.flac', '.mp3'};
  // "01 - Title.flac" or "1-01 - Title.flac" (disc-track)
  static final _trackNamePattern = RegExp(
    r'^(?:(\d+)-)?(\d+)\s*-\s*(.+)\.[^.]+$',
  );
  // "Album (1994)"
  static final _albumYearPattern = RegExp(r'^(.+?)\s*\((\d{4})\)$');

  Future<List<Album>> scan(String root) async {
    final byDir = <String, List<File>>{}; //<album, List<tracks>> later
    await for (final e in Directory(root).list(recursive: true)) {
      if (e is File && _exts.contains(p.extension(e.path).toLowerCase())) {
        byDir.putIfAbsent(p.dirname(e.path), () => []).add(e);
      }
    }
    return [for (final d in byDir.entries) _buildAlbum(d.key, d.value)];
  }

  Album _buildAlbum(String key, List<File> files) {
    final folder = p.basename(key);
    final sep = folder.indexOf(' - ');
    final artist = sep == -1 ? 'Unknown' : folder.substring(0, sep);
    final rest = sep == -1 ? folder : folder.substring(sep + 3);

    final yearMatch = _albumYearPattern.firstMatch(rest);
    final albumTitle = yearMatch?.group(1) ?? rest;
    final year = yearMatch == null ? null : int.parse(yearMatch.group(2)!);

    final cover = File(p.join(key, 'cover.jpg'));

    final tracks = <Track>[];
    for (final f in files) {
      final result = parseName(p.basename(f.path));
      if (result == null) continue;

      final (disc, number, title) = result;
      tracks.add(
        Track(
          path: f.path,
          title: title,
          artist: artist,
          number: number,
          disc: disc,
          duration: Duration.zero,
        ),
      );
    }

    tracks.sort((a, b) {
      final byDisc = a.disc.compareTo(b.disc);
      return byDisc != 0 ? byDisc : a.number.compareTo(b.number);
    });

    return Album(
      path: key,
      title: albumTitle,
      artist: artist,
      year: year,
      coverPath: cover.existsSync() ? cover.path : null,
      tracks: tracks,
    );
  }

  (int disc, int number, String title)? parseName(String fileName) {
    final match = _trackNamePattern.firstMatch(fileName);
    if (match == null) return null;

    return (
      int.parse(match.group(1) ?? '1'),
      int.parse(match.group(2)!),
      match.group(3)!,
    );
  }
}
