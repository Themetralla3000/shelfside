import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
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

  // Tags win, folder and file names are the fallback
  Album _buildAlbum(String key, List<File> files) {
    final folder = p.basename(key);
    final sep = folder.indexOf(' - ');
    final artist = sep == -1 ? 'Unknown' : folder.substring(0, sep);
    final rest = sep == -1 ? folder : folder.substring(sep + 3);

    final yearMatch = _albumYearPattern.firstMatch(rest);
    final albumTitle = yearMatch?.group(1) ?? rest;
    // The folder has the original year, the DATE tag is the edition's
    var year = yearMatch == null ? null : int.parse(yearMatch.group(2)!);

    final coverPath = _existing(p.join(key, 'cover.jpg'));
    final discPath = _existing(p.join(key, 'disc.webp'));

    final tracks = <Track>[];
    String? tagAlbum, tagAlbumArtist;
    for (final f in files) {
      final tags = _readTags(f);
      tagAlbum ??= _text(tags?.album);
      tagAlbumArtist ??= _text(tags?.albumArtist);
      // The MP3 parser returns year 0 when there is none
      final tagYear = tags?.year?.year;
      if (tagYear != null && tagYear > 0) year ??= tagYear;

      final (disc, number, title) =
          parseName(p.basename(f.path)) ??
          (1, 0, p.basenameWithoutExtension(f.path));
      tracks.add(
        Track(
          path: f.path,
          title: _text(tags?.title) ?? title,
          artist: _text(tags?.artist) ?? artist,
          number: tags?.trackNumber ?? number,
          disc: tags?.discNumber ?? disc,
          duration: tags?.duration ?? Duration.zero,
          coverPath: coverPath,
          discPath: discPath,
        ),
      );
    }

    tracks.sort((a, b) {
      final byDisc = a.disc.compareTo(b.disc);
      return byDisc != 0 ? byDisc : a.number.compareTo(b.number);
    });

    return Album(
      path: key,
      title: tagAlbum ?? albumTitle,
      artist: tagAlbumArtist ?? artist,
      year: year,
      coverPath: coverPath,
      // The folder date also changes when a cover or a scan is added
      added: files.first.lastModifiedSync(),
      tracks: tracks,
    );
  }

  // Null if the file cannot be parsed, so one bad file doesn't stop the scan
  AudioMetadata? _readTags(File file) {
    try {
      return readMetadata(file);
    } catch (_) {
      return null;
    }
  }

  String? _existing(String path) => File(path).existsSync() ? path : null;

  String? _text(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();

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
