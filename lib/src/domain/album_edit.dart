// An image of an album: a file, or a URL that is downloaded when saving
class Artwork {
  const Artwork(this.path, {String? preview}) : preview = preview ?? path;

  final String path;
  final String preview; // A smaller version

  bool get isRemote => path.startsWith('https:');
}

// What can be changed of an album
class AlbumEdit {
  const AlbumEdit({
    required this.title,
    required this.artist,
    this.year,
    this.cover,
    this.back,
    this.disc,
    this.booklet = const [],
  });

  final String title, artist;
  final int? year;
  final Artwork? cover, back, disc;
  final List<Artwork> booklet;
}
