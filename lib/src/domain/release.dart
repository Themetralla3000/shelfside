import 'album_edit.dart';

// An edition of an album in MusicBrainz, with its scans
class Release {
  const Release({
    required this.title,
    required this.artist,
    required this.year,
    required this.details,
    required this.tracks,
    this.cover,
    this.back,
    this.disc,
    this.booklet = const [],
  });

  final String title, artist;
  final int? year;
  final List<String> details; // Country, label...
  final int tracks;
  final Artwork? cover, back, disc;
  final List<Artwork> booklet;
}
