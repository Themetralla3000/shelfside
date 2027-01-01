import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

import '../domain/track.dart';
import 'player-service.dart';

// Exposes the player to the OS media controls (MPRIS on Linux)
class MediaSessionService extends BaseAudioHandler {
  MediaSessionService._() {
    _player.currentTrack.distinct().listen(_setTrack);
    _player.playing.listen((_) => _setState());
    // MPRIS clients read the last position sent, once a second is enough
    _player.position
        .map((p) => p.inSeconds)
        .distinct()
        .listen((_) => _setState());
    if (Platform.isAndroid) _shareAudio();
  }

  static Future<void> init() async {
    try {
      await AudioService.init(
        builder: MediaSessionService._,
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'shelfside',
          androidNotificationChannelName: 'Shelfside',
          androidNotificationIcon: 'drawable/ic_notification',
        ),
      );
    } catch (e) {
      // Without media controls the app still works
      debugPrint('No media controls: $e');
    }
  }

  final _player = PlayerService.instance;

  @override
  Future<void> play() => _player.play();
  @override
  Future<void> pause() => _player.pause();
  @override
  Future<void> skipToNext() => _player.next();
  @override
  Future<void> skipToPrevious() => _player.previous();
  @override
  Future<void> seek(Duration position) => _player.seek(position);

  // Pauses for calls, other players and unplugged headphones
  Future<void> _shareAudio() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _player.playing.where((playing) => playing).listen((_) {
      session.setActive(true);
    });
    session.becomingNoisyEventStream.listen((_) => pause());
    var resume = false;
    session.interruptionEventStream.listen((event) {
      if (event.type == .duck) return; // The system lowers the volume
      if (event.begin) {
        // Another player, of type unknown, keeps the sound
        resume = event.type == .pause && _player.isPlaying;
        pause();
      } else if (resume) {
        play();
      }
    });
  }

  void _setTrack(Track? track) {
    if (track == null) return;
    final cover = track.coverPath;
    mediaItem.add(
      MediaItem(
        id: track.path,
        title: track.title,
        artist: track.artist,
        duration: track.duration,
        artUri: cover == null ? null : Uri.file(cover),
      ),
    );
  }

  void _setState() => playbackState.add(
    PlaybackState(
      // The default, idle, is reported as stopped
      processingState: .ready,
      // The buttons of the notification on Android
      controls: [
        MediaControl.skipToPrevious,
        _player.isPlaying ? MediaControl.pause : MediaControl.play,
        MediaControl.skipToNext,
      ],
      systemActions: const {MediaAction.seek},
      playing: _player.isPlaying,
      updatePosition: _player.currentPosition,
    ),
  );
}
