import 'package:audio/src/domain/album.dart';
import 'package:media_kit/media_kit.dart' hide Track;
import 'package:media_kit_libs_audio/media_kit_libs_audio.dart';
import 'package:audio/src/domain/track.dart';

class PlayerService {
  PlayerService._();
  static final PlayerService instance = PlayerService._();
  final _player = Player();
  Future<void> playPlaylist(Album album) async {
    final Playlist p = getPlaylistFromAlbum(album);
    _player.open(p);
    _player.play();
  }

  Playlist getPlaylistFromAlbum(Album a) {
    final List<Media> medias = <Media>[];
    for (final Track t in a.tracks) {
      medias.add(Media(t.path));
    }
    return Playlist(medias);
  }
}
