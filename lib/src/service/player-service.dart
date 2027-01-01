import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart' hide Track;
import 'package:shelfside/src/domain/loop_mode.dart';
import 'package:shelfside/src/domain/track.dart';

class PlayerService {
  PlayerService._();
  static final PlayerService instance = PlayerService._();
  final _player = Player();

  Stream<bool> get playing => _player.stream.playing;
  Stream<Duration> get position => _player.stream.position;
  Stream<Duration> get duration => _player.stream.duration;
  Stream<Track?> get currentTrack => _player.stream.playlist.map(_toTrack);

  double get volume => _player.state.volume; // 0 to 100
  Stream<double> get volumeChanges => _player.stream.volume;
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  LoopMode get loopMode => _toLoopMode(_player.state.playlistMode);
  Stream<LoopMode> get loopModeChanges =>
      _player.stream.playlistMode.map(_toLoopMode);
  Future<void> setLoopMode(LoopMode mode) =>
      _player.setPlaylistMode(switch (mode) {
        LoopMode.off => PlaylistMode.none,
        LoopMode.all => PlaylistMode.loop,
        LoopMode.one => PlaylistMode.single,
      });

  bool get isPlaying => _player.state.playing;
  Duration get currentPosition => _player.state.position;
  Duration get currentDuration => _player.state.duration;
  Track? get current => _toTrack(_player.state.playlist);

  // Whether the queue was started by [playRadio]
  final radio = ValueNotifier(false);

  Future<void> play() => _player.play();
  Future<void> pause() => _player.pause();
  Future<void> playOrPause() => _player.playOrPause();
  Future<void> next() => _player.next();
  Future<void> previous() => _player.previous();
  Future<void> seek(Duration position) => _player.seek(position);
  Future<void> seekBy(Duration offset) {
    final target = currentPosition + offset;
    if (target < Duration.zero) return seek(Duration.zero);
    return seek(target > currentDuration ? currentDuration : target);
  }

  (List<Track>, int) get queue => _toQueue(_player.state.playlist);
  Stream<(List<Track>, int)> get queueChanges =>
      _player.stream.playlist.map(_toQueue);

  Future<void> append(Track track) => _player.add(_toMedia(track));
  Future<void> jump(int index) => _player.jump(index);
  Future<void> remove(int index) => _player.remove(index);
  // [to] is the final position. media_kit expects the one before removing [from]
  Future<void> move(int from, int to) =>
      _player.move(from, to > from ? to + 1 : to);

  // Replaces the queue with [tracks] and starts at [index]
  Future<void> playTracks(
    List<Track> tracks, {
    int index = 0,
    bool shuffle = false,
  }) async {
    radio.value = false;
    final medias = tracks.map(_toMedia).toList();
    if (shuffle) medias.shuffle();
    await _player.open(Playlist(medias, index: index));
  }

  Future<void> playRadio(List<Track> tracks) async {
    await playTracks(tracks, shuffle: true);
    radio.value = true;
  }

  // Loads the queue paused at [position]
  Future<void> restore(List<Track> tracks, int index, Duration position) async {
    // Seeking has no effect until the file is loaded
    final loaded = _player.stream.duration.firstWhere((d) => d > Duration.zero);
    loaded.then((_) => seek(position)).ignore();
    await _player.open(
      Playlist(tracks.map(_toMedia).toList(), index: index),
      play: false,
    );
  }

  LoopMode _toLoopMode(PlaylistMode mode) => switch (mode) {
    PlaylistMode.none => LoopMode.off,
    PlaylistMode.loop => LoopMode.all,
    PlaylistMode.single => LoopMode.one,
  };

  Track? _toTrack(Playlist p) =>
      p.medias.isEmpty ? null : p.medias[p.index].extras?['track'];

  Media _toMedia(Track t) => Media(t.path, extras: {'track': t});

  (List<Track>, int) _toQueue(Playlist p) =>
      ([for (final m in p.medias) m.extras!['track'] as Track], p.index);
}
