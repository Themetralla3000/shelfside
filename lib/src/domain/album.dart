import 'track.dart';

class Album {
  final String path, title, artist;
  final int? year;
  final String? coverPath;
  final DateTime added;
  final List<Track> tracks;
  const Album({
    required this.path,
    required this.title,
    required this.artist,
    this.year,
    this.coverPath,
    required this.added,
    required this.tracks,
  });
}
