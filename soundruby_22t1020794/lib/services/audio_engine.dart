import 'dart:async';

import '../models/song.dart';

/// Giao diện trình phát nhạc trừu tượng giúp tách logic phát khỏi từng nền tảng:
/// - **Web (Chrome/Mac):** dùng `WebHtml5AudioEngine` trực tiếp với `HTMLAudioElement`
///   (tránh lỗi cache `_playlist._id` của `just_audio_web` khi đổi bài).
/// - **Android/Desktop IO:** dùng `JustAudioEngine` (`just_audio` ExoPlayer + `just_audio_background`).
/// - **Unit/Widget Test:** dùng `FakeAudioEngine`.
abstract class AudioEngine {
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
  Stream<void> get completedStream;

  Future<Duration?> loadSong(Song song);
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> stop();
  Future<void> dispose();
}
