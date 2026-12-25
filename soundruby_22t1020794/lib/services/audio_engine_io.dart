import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../models/song.dart';
import 'audio_engine.dart';

/// Trình phát nhạc cho Android/Desktop IO dùng `just_audio` (ExoPlayer hỗ trợ FLAC Hi-Res 16/24-bit)
/// kết hợp `MediaItem` của `just_audio_background` để hiển thị Media Notification & phát chạy nền.
class JustAudioEngine implements AudioEngine {
  JustAudioEngine({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<bool> get playingStream => _player.playingStream;

  @override
  Stream<void> get completedStream => _player.processingStateStream
      .where((state) => state == ProcessingState.completed)
      .map((_) {});

  @override
  Future<Duration?> loadSong(Song song) async {
    await _player.stop();

    final mediaItem = MediaItem(
      id: song.id,
      title: song.title,
      artist: song.artist,
      album: song.album,
      duration: song.duration > Duration.zero ? song.duration : null,
      extras: {'format': song.formatLabel},
    );

    final AudioSource source = switch (song.sourceType) {
      SongSourceType.asset => AudioSource.asset(song.sourceUri, tag: mediaItem),
      SongSourceType.deviceFile || SongSourceType.webBlob => AudioSource.uri(
        Uri.parse(song.sourceUri),
        tag: mediaItem,
      ),
    };

    return _player.setAudioSource(source);
  }

  @override
  Future<void> play() async {
    // Lưu ý quan trọng: trong just_audio, Future trả về của `_player.play()` chỉ
    // complete khi bài hát bị pause/stop hoặc phát hết, nên KHÔNG được await trực tiếp.
    unawaited(_player.play());
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

AudioEngine createPlatformAudioEngine() => JustAudioEngine();
