import '../domain/track.dart';

String formatDuration(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

String formatTracks(List<Track> tracks) {
  if (tracks.isEmpty) return 'Empty';
  final length = tracks.fold(Duration.zero, (d, t) => d + t.duration);
  final minutes = (length.inSeconds / 60).round();
  return '${tracks.length} track${tracks.length == 1 ? '' : 's'} · $minutes min';
}
