import 'track.dart';

// Not named Playlist to avoid the clash with media_kit
class SavedPlaylist {
  final String path, name;
  final List<Track> tracks;
  const SavedPlaylist({
    required this.path,
    required this.name,
    required this.tracks,
  });
}
