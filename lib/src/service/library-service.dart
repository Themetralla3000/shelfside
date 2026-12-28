import '../domain/album.dart';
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
}
