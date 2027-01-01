import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/album.dart';
import '../domain/album_edit.dart';
import 'download.dart';

// The changes of an album go in album.json, inside its folder. The tracks and
// the images that were there are never modified
class AlbumWriter {
  const AlbumWriter(this.root);

  static const fileName = 'album.json';

  final String root; // Of the library

  // Copies the album to the library if it isn't there. Returns its folder
  Future<String> save(
    Album album,
    AlbumEdit edit,
    void Function(String progress) onProgress,
  ) async {
    if (p.isWithin(root, album.path)) {
      await _write(album, edit, album.path, onProgress);
      return album.path;
    }

    final year = edit.year == null ? '' : ' (${edit.year})';
    final name = '${edit.artist} - ${edit.title}$year'.replaceAll(
      RegExp(r'[<>:"/\\|?*]'),
      '_',
    );
    final folder = p.join(root, name);
    if (Directory(folder).existsSync()) {
      throw FileSystemException('It already is in the library', folder);
    }
    // Hidden from the library until it's complete
    final temporary = Directory(p.join(root, '.adding'));
    try {
      if (temporary.existsSync()) temporary.deleteSync(recursive: true);
      for (final (i, track) in album.tracks.indexed) {
        onProgress('Copying ${i + 1} of ${album.tracks.length}');
        final copy = p.join(
          temporary.path,
          // Keeps the folders of the discs
          p.isWithin(album.path, track.path)
              ? p.relative(track.path, from: album.path)
              : p.basename(track.path),
        );
        await Directory(p.dirname(copy)).create(recursive: true);
        await File(track.path).copy(copy);
      }
      await _write(album, edit, temporary.path, onProgress);
      await temporary.rename(folder);
    } catch (_) {
      if (temporary.existsSync()) temporary.deleteSync(recursive: true);
      rethrow;
    }
    return folder;
  }

  Future<void> _write(
    Album album,
    AlbumEdit edit,
    String folder,
    void Function(String progress) onProgress,
  ) async {
    final all = [edit.cover, edit.back, edit.disc, ...edit.booklet].nonNulls;
    final total = all.where((a) => a.isRemote).length;
    var done = 0;
    if (total > 0) onProgress('Downloading $total images');

    // Returns the path inside the folder
    Future<String?> place(Artwork? artwork, String name) async {
      if (artwork == null) return null;
      if (p.isWithin(folder, artwork.path)) {
        return p.relative(artwork.path, from: folder);
      }
      final file = _free(folder, name, p.extension(artwork.path));
      file.createSync(recursive: true);
      if (artwork.isRemote) {
        final bytes = await download(Uri.parse(artwork.path));
        if (bytes == null) {
          file.deleteSync();
          return null;
        }
        await file.writeAsBytes(bytes);
        onProgress('Downloading ${++done} of $total');
      } else {
        await File(artwork.path).copy(file.path);
      }
      return p.relative(file.path, from: folder);
    }

    final placed = await Future.wait([
      place(edit.cover, 'cover'),
      place(edit.back, 'back'),
      place(edit.disc, 'disc'),
      for (final (i, page) in edit.booklet.indexed)
        place(page, p.join('scans', '${'${i + 1}'.padLeft(2, '0')}-Booklet')),
    ]);
    final [cover, back, disc, ...booklet] = placed;
    await File(p.join(folder, fileName)).writeAsString(
      const JsonEncoder.withIndent('  ').convert({
        'title': edit.title,
        'artist': edit.artist,
        'year': edit.year,
        'cover': cover,
        'back': back,
        'disc': disc,
        'booklet': booklet.nonNulls.toList(),
      }),
    );
  }

  // "cover.jpg", or "cover-2.jpg" if it's taken
  File _free(String folder, String name, String extension) {
    var file = File(p.join(folder, '$name$extension'));
    for (var i = 2; file.existsSync(); i++) {
      file = File(p.join(folder, '$name-$i$extension'));
    }
    return file;
  }
}
