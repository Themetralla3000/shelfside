import '../domain/album.dart';
import '../domain/track.dart';
import '../application/library_scanner.dart';

// singleton class for consulting the full library
class LibraryService {
  LibraryService._();
  static final LibraryService instance = LibraryService._();

  final _scanner = LibraryScanner();
  List<Album> _albums = const [];

  List<Album> get albums => _albums;

  Future<void> load(String root) async {
    _albums = List.unmodifiable(await _scanner.scan(root));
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
