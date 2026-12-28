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

  Future<void> playPlaylist(Album album) async {
    final Playlist p = getPlaylistFromAlbum(album);
    _player.open(p);
    _player.play();
  }

  Playlist getPlaylistFromAlbum(Album a) {
    final List<Media> medias = <Media>[];
    for (final Track t in a.tracks) {
      medias.add(Media(t.path, extras: {'track': t}));
    }
    return Playlist(medias);
  }
}
