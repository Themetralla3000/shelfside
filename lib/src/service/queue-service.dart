import '../domain/track.dart';
import 'player-service.dart';

class QueueService {
  QueueService._();
  static final QueueService instance = QueueService._();

  final _player = PlayerService.instance;

  // Queued tracks and the index of the current one
  (List<Track>, int) get current => _player.queue;
  Stream<(List<Track>, int)> get changes => _player.queueChanges;

  // Adds the track at the end. If the queue is empty, starts it
  Future<void> append(Track track) =>
      current.$1.isEmpty ? _player.playTracks([track]) : _player.append(track);

  // Adds the track after the current one
  Future<void> playNext(Track track) async {
    final (tracks, index) = current;
    await append(track);
    if (tracks.isNotEmpty) await move(tracks.length, index + 1);
  }

  Future<void> jump(int index) => _player.jump(index);
  Future<void> move(int from, int to) => _player.move(from, to);
  Future<void> remove(int index) => _player.remove(index);

  // Removes everything after the current track
  Future<void> clearUpcoming() async {
    final (tracks, index) = current;
    for (var i = tracks.length - 1; i > index; i--) {
      await _player.remove(i);
    }
  }
}
