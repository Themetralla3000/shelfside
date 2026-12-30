class Track {
  final String path, title, artist;
  final int disc, number;
  final Duration duration;
  final String? coverPath;

  const Track({
    required this.path,
    required this.title,
    required this.artist,
    required this.number,
    required this.disc,
    required this.duration,
    this.coverPath,
  });
}
