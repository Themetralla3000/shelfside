import 'package:audio/src/domain/album.dart';
import 'package:media_kit/media_kit.dart' hide Track;
import 'package:audio/src/domain/track.dart';

class PlayerService {
  PlayerService._();
  static final PlayerService instance = PlayerService._();
  final _player = Player();

  Stream<bool> get playing => _player.stream.playing;
  Stream<Duration> get position => _player.stream.position;
  Stream<Duration> get duration => _player.stream.duration;
  Stream<Track?> get currentTrack => _player.stream.playlist.map(
    (p) => p.medias.isEmpty ? null : p.medias[p.index].extras?['track'],
  );

  Future<void> playOrPause() => _player.playOrPause();
  Future<void> next() => _player.next();
  Future<void> previous() => _player.previous();
  Future<void> seek(Duration position) => _player.seek(position);

  // Plays the whole album, starting at the track in [index]
  Future<void> playPlaylist(
    Album album, {
    int index = 0,
    bool shuffle = false,
  }) async {
    final tracks = [...album.tracks];
    if (shuffle) tracks.shuffle();
    await _player.open(Playlist(tracks.map(_toMedia).toList(), index: index));
  }

  bool get hasPlaylist => _player.state.playlist.medias.isNotEmpty;

  Future<void> playTrack(Track track) => _player.open(_toMedia(track));
  Future<void> append(Track track) => _player.add(_toMedia(track));

  Media _toMedia(Track t) => Media(t.path, extras: {'track': t});
}
