import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';
import '../core/utils/artwork_color_extractor.dart';
import '../core/utils/lrc_parser.dart';
import '../models/lyric_line.dart';
import '../models/song.dart';
import '../services/audio_engine.dart';
import '../services/audio_engine_factory.dart';
import 'library_store.dart';

/// Chế độ lặp lại bài hát.
enum PlaybackRepeatMode {
  off,
  all,
  one,
}

/// Bộ điều khiển phát nhạc trung tâm của SoundRUBY:
/// quản lý hàng đợi (`Queue`), phát/tạm dừng, tua, Shuffle/Repeat, hẹn giờ tắt nhạc,
/// lời bài hát đồng bộ, màu Ambient Glow và tự động ghi nhớ bài nghe dở.
class AudioPlayerController extends ChangeNotifier {
  AudioPlayerController({
    required this.libraryStore,
    AudioEngine? engine,
  }) : _engine = engine ?? createPlatformAudioEngine() {
    _bindEngineStreams();
  }

  final LibraryStore libraryStore;
  final AudioEngine _engine;
  final Random _random = Random();

  final List<Song> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _isLoading = false;
  /// `ValueNotifier` riêng cho tiến độ phát nhạc để chỉ cập nhật thanh tua / Lyrics,
  /// không kéo toàn bộ `AppShell`, `LibraryScreen` và `QueuePanel` rebuild mỗi 250 ms.
  final ValueNotifier<Duration> positionListenable =
      ValueNotifier<Duration>(Duration.zero);
  Duration _duration = Duration.zero;
  bool _shuffleEnabled = false;
  PlaybackRepeatMode _repeatMode = PlaybackRepeatMode.off;

  /// `ValueNotifier` riêng cho màu ánh sáng nền (`Ambient Glow`) để nền chỉ rebuild khi đổi màu bài hát.
  final ValueNotifier<Color> ambientColorListenable =
      ValueNotifier<Color>(SoundRubyColors.rubySoft);
  List<LyricLine> _currentLyrics = const [];
  String? _errorMessage;

  DateTime _lastSnapshotSavedAt = DateTime.fromMillisecondsSinceEpoch(0);
  int _loadRequestId = 0;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration?>? _durSub;
  StreamSubscription<bool>? _playSub;
  StreamSubscription<void>? _completeSub;
  bool _disposed = false;

  // --- Getters ---
  List<Song> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
          ? _queue[_currentIndex]
          : null;
  bool get hasTrack => currentSong != null;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  Duration get position => positionListenable.value;
  Duration get duration => _duration;
  bool get shuffleEnabled => _shuffleEnabled;
  PlaybackRepeatMode get repeatMode => _repeatMode;
  Color get ambientColor => ambientColorListenable.value;
  List<LyricLine> get currentLyrics => _currentLyrics;
  String? get errorMessage => _errorMessage;

  void _bindEngineStreams() {
    _posSub = _engine.positionStream.listen((pos) {
      if (_disposed) return;
      if ((pos.inMilliseconds - positionListenable.value.inMilliseconds).abs() >=
              150 ||
          pos == Duration.zero) {
        positionListenable.value = pos;
      }
      _throttledSaveSnapshot();
    });

    _durSub = _engine.durationStream.listen((dur) {
      if (_disposed || dur == null || dur <= Duration.zero) return;
      _duration = dur;
      final active = currentSong;
      if (active != null && active.duration != dur) {
        _queue[_currentIndex] = active.copyWith(duration: dur);
        libraryStore.updateSongDuration(active.id, dur);
      }
      notifyListeners();
    });

    _playSub = _engine.playingStream.listen((playing) {
      if (_disposed) return;
      if (_isPlaying != playing) {
        _isPlaying = playing;
        notifyListeners();
      }
    });

    _completeSub = _engine.completedStream.listen((_) {
      if (_disposed) return;
      unawaited(_handleTrackCompleted());
    });
  }

  /// Khôi phục trạng thái Shuffle/Repeat và bài đang nghe dở gần nhất (không tự động phát ồn).
  Future<void> restoreLastPlayback() async {
    _shuffleEnabled = libraryStore.savedShuffle;
    final repeatIdx = libraryStore.savedRepeatIndex.clamp(
      0,
      PlaybackRepeatMode.values.length - 1,
    );
    _repeatMode = PlaybackRepeatMode.values[repeatIdx];

    final all = libraryStore.allSongs;
    if (all.isEmpty) {
      notifyListeners();
      return;
    }

    final savedId = libraryStore.lastPlayedSongId;
    final target = (savedId != null ? libraryStore.findSongById(savedId) : null) ??
        all.first;
    final initialPos =
        savedId == target.id ? libraryStore.lastPlayedPosition : Duration.zero;

    _queue
      ..clear()
      ..addAll(all);
    _currentIndex = _queue.indexWhere((s) => s.id == target.id);
    if (_currentIndex < 0) _currentIndex = 0;

    final song = _queue[_currentIndex];
    _duration = song.duration;
    positionListenable.value =
        initialPos > song.duration && song.duration > Duration.zero
            ? Duration.zero
            : initialPos;
    _currentLyrics = LrcParser.parse(song.rawLyrics);
    notifyListeners();

    unawaited(_refreshAmbientColor(song));
    try {
      final loadedDuration = await _engine.loadSong(song);
      if (loadedDuration != null && loadedDuration > Duration.zero) {
        _duration = loadedDuration;
      }
      if (positionListenable.value > Duration.zero) {
        await _engine.seek(positionListenable.value);
      }
    } catch (_) {
      // Giữ trạng thái chờ sẵn sàng, không làm vỡ khởi động ứng dụng
    }
    if (!_disposed) notifyListeners();
  }

  /// Phát ngay 1 bài hát và tùy chọn thay hàng đợi bằng [queue].
  Future<void> playSong(Song song, {List<Song>? queue}) async {
    if (queue != null && queue.isNotEmpty) {
      _queue
        ..clear()
        ..addAll(queue);
      final idx = _queue.indexWhere((s) => s.id == song.id);
      if (idx >= 0) {
        _currentIndex = idx;
      } else {
        _queue.insert(0, song);
        _currentIndex = 0;
      }
    } else {
      final existingIdx = _queue.indexWhere((s) => s.id == song.id);
      if (existingIdx >= 0) {
        _currentIndex = existingIdx;
      } else {
        _queue.add(song);
        _currentIndex = _queue.length - 1;
      }
    }

    await _loadAndPlayIndex(_currentIndex);
  }

  /// Phát cả một danh sách (Album, Artist, Playlist hoặc toàn bộ Tracks).
  Future<void> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
  }) async {
    if (songs.isEmpty) return;
    final working = List<Song>.from(songs);
    if (shuffle) {
      _shuffleEnabled = true;
      working.shuffle(_random);
      startIndex = 0;
    }
    _queue
      ..clear()
      ..addAll(working);
    _currentIndex = startIndex.clamp(0, _queue.length - 1);
    await _loadAndPlayIndex(_currentIndex);
  }

  /// Chèn bài hát vào ngay sau bài đang phát (`Play Next`).
  void playNext(Song song) {
    if (_queue.isEmpty || _currentIndex < 0) {
      unawaited(playSong(song));
      return;
    }
    final insertAt = (_currentIndex + 1).clamp(0, _queue.length);
    _queue.insert(insertAt, song);
    notifyListeners();
  }

  /// Thêm bài hát vào cuối hàng đợi (`Add to Queue`).
  void addToQueue(Song song) {
    if (_queue.isEmpty) {
      _queue.add(song);
      _currentIndex = 0;
      _duration = song.duration;
      _currentLyrics = LrcParser.parse(song.rawLyrics);
      unawaited(_refreshAmbientColor(song));
    } else {
      _queue.add(song);
    }
    notifyListeners();
  }

  /// Kéo thả sắp xếp lại thứ tự hàng đợi (`ReorderableListView.onReorderItem`).
  /// [newIndex] là chỉ số đích đã được hiệu chỉnh sau khi tách phần tử ở [oldIndex].
  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _queue.length) return;
    newIndex = newIndex.clamp(0, _queue.length - 1);
    if (oldIndex == newIndex) return;

    final activeSong = currentSong;
    final moved = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, moved);

    if (activeSong != null) {
      if (_currentIndex == oldIndex) {
        _currentIndex = newIndex;
      } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
        _currentIndex -= 1;
      } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
        _currentIndex += 1;
      }
    }
    notifyListeners();
  }

  /// Gỡ 1 bài khỏi hàng đợi tại vị trí [index].
  Future<void> removeFromQueue(int index) async {
    if (index < 0 || index >= _queue.length) return;
    final removingCurrent = index == _currentIndex;
    _queue.removeAt(index);

    if (_queue.isEmpty) {
      await clearQueue();
      return;
    }

    if (removingCurrent) {
      _currentIndex = index.clamp(0, _queue.length - 1);
      if (_isPlaying) {
        await _loadAndPlayIndex(_currentIndex);
      } else {
        await _prepareIndexWithoutAutoplay(_currentIndex);
      }
    } else if (index < _currentIndex) {
      _currentIndex -= 1;
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  /// Xóa toàn bộ hàng đợi và dừng phát.
  Future<void> clearQueue() async {
    _queue.clear();
    _currentIndex = -1;
    _isPlaying = false;
    positionListenable.value = Duration.zero;
    _duration = Duration.zero;
    _currentLyrics = const [];
    ambientColorListenable.value = SoundRubyColors.rubySoft;
    await _engine.stop();
    notifyListeners();
    await _saveSnapshotNow();
  }

  Future<void> togglePlayPause() async {
    if (currentSong == null) {
      if (libraryStore.filteredTracks.isNotEmpty) {
        await playQueue(libraryStore.filteredTracks);
      }
      return;
    }

    if (_isPlaying) {
      await _engine.pause();
      await _saveSnapshotNow();
    } else {
      try {
        await _engine.play();
      } catch (_) {
        // Nếu audio source chưa được nạp trước đó, nạp lại rồi phát
        await _loadAndPlayIndex(_currentIndex);
      }
    }
  }

  Future<void> seek(Duration target) async {
    final maxDur = _duration > Duration.zero ? _duration : target;
    final clamped = Duration(
      milliseconds: target.inMilliseconds.clamp(0, maxDur.inMilliseconds),
    );
    positionListenable.value = clamped;
    await _engine.seek(clamped);
    await _saveSnapshotNow();
  }

  Future<void> seekBy(Duration delta) async {
    if (currentSong == null) return;
    await seek(positionListenable.value + delta);
  }

  Future<void> nextSong() async {
    if (_queue.isEmpty) return;
    final nextIndex = _resolveNextIndex(manual: true);
    if (nextIndex == null) {
      await _engine.pause();
      await seek(Duration.zero);
      return;
    }
    _currentIndex = nextIndex;
    await _loadAndPlayIndex(_currentIndex);
  }

  Future<void> previousSong() async {
    if (_queue.isEmpty) return;
    // Nếu đã phát quá 3 giây thì tua về đầu bài giống chuẩn các trình phát nhạc
    if (positionListenable.value.inSeconds >= 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex -= 1;
    } else if (_repeatMode == PlaybackRepeatMode.all) {
      _currentIndex = _queue.length - 1;
    } else {
      await seek(Duration.zero);
      return;
    }
    await _loadAndPlayIndex(_currentIndex);
  }

  void toggleShuffle() {
    _shuffleEnabled = !_shuffleEnabled;
    notifyListeners();
    unawaited(_saveSnapshotNow());
  }

  void cycleRepeatMode() {
    final next = (_repeatMode.index + 1) % PlaybackRepeatMode.values.length;
    _repeatMode = PlaybackRepeatMode.values[next];
    notifyListeners();
    unawaited(_saveSnapshotNow());
  }

  /// Đồng bộ lại metadata/lời bài hát nếu bài đang phát vừa được gắn thêm `.lrc`.
  void syncSongMetadataFromLibrary() {
    bool changed = false;
    for (int i = 0; i < _queue.length; i++) {
      final latest = libraryStore.findSongById(_queue[i].id);
      if (latest != null && latest.rawLyrics != _queue[i].rawLyrics) {
        _queue[i] = latest;
        changed = true;
      }
    }
    final active = currentSong;
    if (changed && active != null) {
      _currentLyrics = LrcParser.parse(active.rawLyrics);
      notifyListeners();
    }
  }

  Future<void> _loadAndPlayIndex(int index) async {
    if (index < 0 || index >= _queue.length) return;
    final requestId = ++_loadRequestId;
    final song = _queue[index];

    _isLoading = true;
    _errorMessage = null;
    positionListenable.value = Duration.zero;
    _duration = song.duration;
    _currentLyrics = LrcParser.parse(song.rawLyrics);
    notifyListeners();

    unawaited(_refreshAmbientColor(song));
    unawaited(libraryStore.recordRecentPlay(song.id));

    try {
      final loadedDur = await _engine.loadSong(song);
      if (_disposed || requestId != _loadRequestId) return;

      if (loadedDur != null && loadedDur > Duration.zero) {
        _duration = loadedDur;
        if (index < _queue.length && _queue[index].id == song.id) {
          _queue[index] = song.copyWith(duration: loadedDur);
        }
        libraryStore.updateSongDuration(song.id, loadedDur);
      }
      await _engine.play();
      if (_disposed || requestId != _loadRequestId) return;
      await _saveSnapshotNow();
    } catch (_) {
      if (_disposed || requestId != _loadRequestId) return;
      _errorMessage =
          'Không thể phát "${song.title}". Vui lòng kiểm tra định dạng hoặc chọn lại file.';
    } finally {
      if (!_disposed && requestId == _loadRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _prepareIndexWithoutAutoplay(int index) async {
    final song = _queue[index];
    positionListenable.value = Duration.zero;
    _duration = song.duration;
    _currentLyrics = LrcParser.parse(song.rawLyrics);
    unawaited(_refreshAmbientColor(song));
    notifyListeners();
    try {
      await _engine.loadSong(song);
    } catch (_) {
      // Bỏ qua lỗi khi chuẩn bị trước không tự phát
    }
  }

  Future<void> _handleTrackCompleted() async {
    if (_queue.isEmpty) return;
    if (_repeatMode == PlaybackRepeatMode.one) {
      await seek(Duration.zero);
      await _engine.play();
      return;
    }
    final nextIndex = _resolveNextIndex(manual: false);
    if (nextIndex == null) {
      await _engine.pause();
      await seek(Duration.zero);
      return;
    }
    _currentIndex = nextIndex;
    await _loadAndPlayIndex(_currentIndex);
  }

  int? _resolveNextIndex({required bool manual}) {
    if (_queue.isEmpty) return null;
    if (_queue.length == 1) {
      if (_repeatMode == PlaybackRepeatMode.all ||
          _repeatMode == PlaybackRepeatMode.one) {
        return 0;
      }
      return null;
    }
    if (_shuffleEnabled) {
      int candidate = _currentIndex;
      while (candidate == _currentIndex) {
        candidate = _random.nextInt(_queue.length);
      }
      return candidate;
    }
    if (_currentIndex + 1 < _queue.length) {
      return _currentIndex + 1;
    }
    if (_repeatMode == PlaybackRepeatMode.all || manual) {
      return 0;
    }
    return null;
  }

  Future<void> _refreshAmbientColor(Song song) async {
    final color = await ArtworkColorExtractor.extractForSong(
      cacheKey: song.id,
      coverBytes: song.coverBytes,
      coverAssetPath: song.coverAssetPath,
    );
    if (_disposed || currentSong?.id != song.id) return;
    if (ambientColorListenable.value != color) {
      ambientColorListenable.value = color;
    }
  }

  void _throttledSaveSnapshot() {
    final now = DateTime.now();
    if (now.difference(_lastSnapshotSavedAt).inSeconds < 5) return;
    _lastSnapshotSavedAt = now;
    unawaited(_saveSnapshotNow());
  }

  Future<void> _saveSnapshotNow() {
    return libraryStore.savePlaybackSnapshot(
      songId: currentSong?.id,
      position: positionListenable.value,
      shuffle: _shuffleEnabled,
      repeatIndex: _repeatMode.index,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_posSub?.cancel());
    unawaited(_durSub?.cancel());
    unawaited(_playSub?.cancel());
    unawaited(_completeSub?.cancel());
    positionListenable.dispose();
    ambientColorListenable.dispose();
    unawaited(_engine.dispose());
    super.dispose();
  }
}
