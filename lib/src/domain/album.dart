import 'track.dart';

class Album {
  final String path, title, artist;
  final int? year;
  final String? coverPath, backPath;
  final List<String> booklet; // Paths of its scanned pages
  final DateTime added;
  final List<Track> tracks;
  const Album({
    required this.path,
    required this.title,
    required this.artist,
    this.year,
    this.coverPath,
    this.backPath,
    this.booklet = const [],
    required this.added,
    required this.tracks,
  });
}
