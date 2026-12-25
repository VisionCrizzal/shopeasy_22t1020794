import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:web/web.dart' as web;

import '../models/song.dart';
import 'audio_engine.dart';

/// Trình phát âm thanh trực tiếp bằng HTML5 `<audio>` cho **Flutter Web (Chrome/Chromium)**:
/// - Tránh lỗi cache `_audioSourcePlayers[_playlist._id]` của `just_audio_web 0.4.16`
///   khiến mọi lệnh đổi bài tiếp theo đều bị phát lại bài đầu tiên.
/// - Phát native file FLAC Hi-Res 24-bit/96kHz/176.4kHz từ `blob:` URL không bị copy RAM.
/// - Cập nhật MediaSession (tên bài, nghệ sĩ, album) lên thanh media Chrome & macOS.
class WebHtml5AudioEngine implements AudioEngine {
  WebHtml5AudioEngine() {
    _audio = web.document.createElement('audio') as web.HTMLAudioElement;
    _audio.preload = 'auto';
    _bindDomEvents();
  }

  late final web.HTMLAudioElement _audio;
  final Map<String, String> _assetBlobUrls = {};
  final _posController = StreamController<Duration>.broadcast();
  final _durController = StreamController<Duration?>.broadcast();
  final _playController = StreamController<bool>.broadcast();
  final _completeController = StreamController<void>.broadcast();

  Completer<Duration?>? _metadataCompleter;
  bool _disposed = false;

  void _bindDomEvents() {
    _audio.addEventListener(
      'timeupdate',
      (web.Event _) {
        if (_disposed) return;
        final seconds = _audio.currentTime;
        if (seconds.isFinite && seconds >= 0) {
          _posController.add(Duration(milliseconds: (seconds * 1000).round()));
        }
      }.toJS,
    );

    void onMetadataReady(web.Event _) {
      if (_disposed) return;
      final duration = _readAudioDuration();
      if (duration != null && duration > Duration.zero) {
        _durController.add(duration);
      }
      if (_metadataCompleter != null && !_metadataCompleter!.isCompleted) {
        _metadataCompleter!.complete(duration);
      }
    }

    _audio.addEventListener('loadedmetadata', onMetadataReady.toJS);
    _audio.addEventListener('durationchange', onMetadataReady.toJS);

    _audio.addEventListener(
      'play',
      (web.Event _) {
        if (!_disposed) _playController.add(true);
      }.toJS,
    );

    _audio.addEventListener(
      'playing',
      (web.Event _) {
        if (!_disposed) _playController.add(true);
      }.toJS,
    );

    _audio.addEventListener(
      'pause',
      (web.Event _) {
        if (!_disposed) _playController.add(false);
      }.toJS,
    );

    _audio.addEventListener(
      'ended',
      (web.Event _) {
        if (_disposed) return;
        _playController.add(false);
        _completeController.add(null);
      }.toJS,
    );

    _audio.addEventListener(
      'error',
      (web.Event _) {
        if (_disposed) return;
        _playController.add(false);
        if (_metadataCompleter != null && !_metadataCompleter!.isCompleted) {
          _metadataCompleter!.completeError(
            StateError('HTMLAudioElement failed to load audio source'),
          );
        }
      }.toJS,
    );
  }

  Duration? _readAudioDuration() {
    final seconds = _audio.duration;
    if (seconds.isFinite && seconds > 0) {
      return Duration(milliseconds: (seconds * 1000).round());
    }
    return null;
  }

  @override
  Stream<Duration> get positionStream => _posController.stream;

  @override
  Stream<Duration?> get durationStream => _durController.stream;

  @override
  Stream<bool> get playingStream => _playController.stream;

  @override
  Stream<void> get completedStream => _completeController.stream;

  @override
  Future<Duration?> loadSong(Song song) async {
    _audio.pause();
    _playController.add(false);

    if (_metadataCompleter != null && !_metadataCompleter!.isCompleted) {
      _metadataCompleter!.complete(null);
    }

    final resolvedSrc = await _resolveWebSourceUrl(song);
    final completer = Completer<Duration?>();
    _metadataCompleter = completer;

    _audio.src = resolvedSrc;
    _audio.currentTime = 0;
    _audio.load();

    _updateMediaSessionMetadata(song);

    try {
      final loaded = await completer.future.timeout(
        const Duration(seconds: 6),
        onTimeout: () => _readAudioDuration(),
      );
      return loaded ?? (song.duration > Duration.zero ? song.duration : null);
    } finally {
      if (_metadataCompleter == completer) {
        _metadataCompleter = null;
      }
    }
  }

  Future<String> _resolveWebSourceUrl(Song song) async {
    if (song.sourceType != SongSourceType.asset) {
      return song.sourceUri;
    }

    final cached = _assetBlobUrls[song.sourceUri];
    if (cached != null) return cached;

    final data = await rootBundle.load(song.sourceUri);
    final bytes = data.buffer.asUint8List();
    final blob = web.Blob(
      <JSAny>[bytes.toJS].toJS,
      web.BlobPropertyBag(type: _mimeTypeForFormat(song.format)),
    );
    final blobUrl = web.URL.createObjectURL(blob);
    _assetBlobUrls[song.sourceUri] = blobUrl;
    return blobUrl;
  }

  void _updateMediaSessionMetadata(Song song) {
    try {
      web.window.navigator.mediaSession.metadata = web.MediaMetadata(
        web.MediaMetadataInit(
          title: song.title,
          artist: song.artist,
          album: song.album,
        ),
      );
    } catch (_) {
      // Bỏ qua nếu trình duyệt không bật MediaSession API
    }
  }

  String _mimeTypeForFormat(String format) => switch (format.toUpperCase()) {
    'FLAC' => 'audio/flac',
    'WAV' => 'audio/wav',
    'OGG' => 'audio/ogg',
    'M4A' => 'audio/mp4',
    'AAC' => 'audio/aac',
    _ => 'audio/mpeg',
  };

  @override
  Future<void> play() async {
    await _audio.play().toDart;
  }

  @override
  Future<void> pause() async {
    _audio.pause();
  }

  @override
  Future<void> seek(Duration position) async {
    final seconds = position.inMilliseconds / 1000.0;
    if (seconds.isFinite && seconds >= 0) {
      _audio.currentTime = seconds;
      _posController.add(position);
    }
  }

  @override
  Future<void> stop() async {
    _audio.pause();
    _audio.currentTime = 0;
    _audio.removeAttribute('src');
    _audio.load();
    _playController.add(false);
    _posController.add(Duration.zero);
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _audio.pause();
    _audio.removeAttribute('src');
    for (final url in _assetBlobUrls.values) {
      web.URL.revokeObjectURL(url);
    }
    _assetBlobUrls.clear();
    await _posController.close();
    await _durController.close();
    await _playController.close();
    await _completeController.close();
  }
}

AudioEngine createPlatformAudioEngine() => WebHtml5AudioEngine();
