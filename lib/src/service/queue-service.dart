import '../domain/track.dart';
import 'player-service.dart';

class QueueService {
  QueueService._();
  static final QueueService instance = QueueService._();

  final _player = PlayerService.instance;

  // Adds the track at the end. If nothing has been played yet, starts it
  Future<void> append(Track track) =>
      _player.hasPlaylist ? _player.append(track) : _player.playTrack(track);
}
