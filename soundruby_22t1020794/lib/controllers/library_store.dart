import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/demo_song_catalog.dart';
import '../models/album_group.dart';
import '../models/artist_group.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../services/device_storage_service_factory.dart';
import '../services/local_file_import_service.dart';

/// 4 mục phân loại trong Library của SoundRUBY (theo ảnh tham khảo BitSpring).
enum LibraryCategory {
  albums,
  artists,
  tracks,
  playlists,
}

/// Các tiêu chí sắp xếp danh sách bài hát.
enum TrackSortField {
  title,
  artist,
  album,
  duration,
  quality,
}

/// Quản lý toàn bộ kho nhạc, 4 categories (`Albums`/`Artists`/`Tracks`/`Playlists`),
/// tìm kiếm, sắp xếp, lọc Hi-Res/Yêu thích, quyền bộ nhớ và lưu trữ cục bộ `SharedPreferences`.
class LibraryStore extends ChangeNotifier {
  LibraryStore({
    DeviceStorageService? storageService,
    LocalFileImportService? importService,
    List<Song>? initialSongs,
  })  : _storageService = storageService ?? createDeviceStorageService(),
        _importService = importService ?? LocalFileImportService(),
        _songs = List<Song>.from(initialSongs ?? [DemoSongCatalog.demoTrack]);

  static const String _kFavoritesKey = 'soundruby_favorites_v1';
  static const String _kPlaylistsKey = 'soundruby_playlists_v1';
  static const String _kRecentsKey = 'soundruby_recents_v1';
  static const String _kThemeKey = 'soundruby_dark_theme_v1';
  static const String _kLastSongIdKey = 'soundruby_last_song_id_v1';
  static const String _kLastPositionMsKey = 'soundruby_last_position_ms_v1';
  static const String _kShuffleKey = 'soundruby_shuffle_v1';
  static const String _kRepeatKey = 'soundruby_repeat_v1';
  static const String _kSavedFilePathsKey = 'soundruby_saved_file_paths_v1';

  final DeviceStorageService _storageService;
  final LocalFileImportService _importService;

  final List<Song> _songs;
  final Set<String> _favoriteIds = {};
  final List<Playlist> _playlists = [];
  final List<String> _recentIds = [];
  final List<String> _savedFilePaths = [];

  LibraryCategory _selectedCategory = LibraryCategory.tracks;
  TrackSortField _sortField = TrackSortField.title;
  bool _sortAscending = true;
  String _searchQuery = '';
  bool _hiResOnly = false;
  bool _favoritesOnly = false;
  /// `ValueNotifier` riêng cho Dark/Light Theme để `MaterialApp` không phải rebuild mỗi khi gõ Search hoặc lọc bài.
  final ValueNotifier<ThemeMode> themeModeListenable =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  StoragePermissionState _permissionState = StoragePermissionState.unknown;
  bool _isScanning = false;
  /// `ValueNotifier` riêng cho trạng thái nạp file (`Add files`) để `QueuePanel` & `AppBar` không rebuild khi gõ Search.
  final ValueNotifier<bool> isImportingListenable = ValueNotifier<bool>(false);
  /// Đếm số lần thay đổi trạng thái yêu thích để `NowPlayingScreen` chỉ cập nhật khi người dùng thả/bỏ tim.
  final ValueNotifier<int> favoritesVersionListenable = ValueNotifier<int>(0);
  String? _statusMessage;

  String? _lastPlayedSongId;
  int _lastPlayedPositionMs = 0;
  bool _savedShuffle = false;
  int _savedRepeatIndex = 0;

  // Bộ đệm kết quả lọc/gom nhóm + gộp ảnh bìa trùng nhau để tiết kiệm CPU & RAM khi nạp nhiều bài FLAC
  List<Song>? _cachedFilteredTracks;
  List<AlbumGroup>? _cachedAlbums;
  List<ArtistGroup>? _cachedArtists;
  List<Playlist>? _cachedFilteredPlaylists;
  List<Song>? _cachedFavoriteSongs;
  List<Song>? _cachedRecentSongs;
  final Map<int, List<Uint8List>> _coverPoolByLength = {};

  void _invalidateDerivedCaches() {
    _cachedFilteredTracks = null;
    _cachedAlbums = null;
    _cachedArtists = null;
    _cachedFilteredPlaylists = null;
    _cachedFavoriteSongs = null;
    _cachedRecentSongs = null;
  }

  void _notifyChanged() {
    _invalidateDerivedCaches();
    notifyListeners();
  }

  /// Tái sử dụng cùng một tham chiếu `Uint8List` cho các bài chung bìa album
  /// giúp `ImageCache` của Flutter chia sẻ đúng 1 texture GPU thay vì giải mã trùng lặp.
  Uint8List? _internCoverBytes(Uint8List? bytes) {
    if (bytes == null || bytes.isEmpty) return bytes;
    final bucket = _coverPoolByLength.putIfAbsent(bytes.length, () => []);
    for (final existing in bucket) {
      if (_bytesEqualFast(existing, bytes)) {
        return existing;
      }
    }
    bucket.add(bytes);
    return bytes;
  }

  static bool _bytesEqualFast(Uint8List a, Uint8List b) {
    if (identical(a, b)) return true;
    final len = a.length;
    if (len != b.length) return false;
    // Kiểm tra nhanh đầu, giữa, cuối trước khi so sánh toàn bộ
    if (a[0] != b[0] || a[len >> 1] != b[len >> 1] || a[len - 1] != b[len - 1]) {
      return false;
    }
    final step = len > 4096 ? len ~/ 64 : 1;
    for (int i = 0; i < len; i += step) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // --- Getters ---
  List<Song> get allSongs => List.unmodifiable(_songs);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<Playlist> get playlists => List.unmodifiable(_playlists);
  List<String> get recentIds => List.unmodifiable(_recentIds);

  LibraryCategory get selectedCategory => _selectedCategory;
  TrackSortField get sortField => _sortField;
  bool get sortAscending => _sortAscending;
  String get searchQuery => _searchQuery;
  bool get hiResOnly => _hiResOnly;
  bool get favoritesOnly => _favoritesOnly;
  ThemeMode get themeMode => themeModeListenable.value;

  StoragePermissionState get permissionState => _permissionState;
  bool get isScanning => _isScanning;
  bool get isImporting => isImportingListenable.value;
  String? get statusMessage => _statusMessage;

  String? get lastPlayedSongId => _lastPlayedSongId;
  Duration get lastPlayedPosition =>
      Duration(milliseconds: _lastPlayedPositionMs);
  bool get savedShuffle => _savedShuffle;
  int get savedRepeatIndex => _savedRepeatIndex;

  bool isFavorite(String songId) => _favoriteIds.contains(songId);

  Song? findSongById(String id) {
    for (final song in _songs) {
      if (song.id == id) return song;
    }
    return null;
  }

  List<Song> get favoriteSongs => _cachedFavoriteSongs ??=
      _songs.where((s) => _favoriteIds.contains(s.id)).toList(growable: false);

  List<Song> get recentSongs {
    final cached = _cachedRecentSongs;
    if (cached != null) return cached;
    final result = <Song>[];
    for (final id in _recentIds) {
      final song = findSongById(id);
      if (song != null) result.add(song);
    }
    return _cachedRecentSongs = List.unmodifiable(result);
  }

  List<Song> songsForPlaylist(Playlist playlist) {
    final result = <Song>[];
    for (final id in playlist.songIds) {
      final song = findSongById(id);
      if (song != null) result.add(song);
    }
    return result;
  }

  /// Danh sách bài hát đã áp dụng đồng thời Search + Hi-Res only + Favorites + Sort (có bộ đệm O(1)).
  List<Song> get filteredTracks {
    final cached = _cachedFilteredTracks;
    if (cached != null) return cached;

    final query = _searchQuery.trim().toLowerCase();
    final filtered = _songs.where((song) {
      if (_hiResOnly && !song.isHiRes) return false;
      if (_favoritesOnly && !_favoriteIds.contains(song.id)) return false;
      if (query.isNotEmpty) {
        final matchesTitle = song.title.toLowerCase().contains(query);
        final matchesArtist = song.artist.toLowerCase().contains(query);
        final matchesAlbum = song.album.toLowerCase().contains(query);
        final matchesFormat = song.formatLabel.toLowerCase().contains(query);
        if (!matchesTitle && !matchesArtist && !matchesAlbum && !matchesFormat) {
          return false;
        }
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      final cmp = switch (_sortField) {
        TrackSortField.title =>
          a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        TrackSortField.artist =>
          a.artist.toLowerCase().compareTo(b.artist.toLowerCase()),
        TrackSortField.album =>
          a.album.toLowerCase().compareTo(b.album.toLowerCase()),
        TrackSortField.duration => a.duration.compareTo(b.duration),
        TrackSortField.quality => b.qualityRank.compareTo(a.qualityRank),
      };
      return _sortAscending ? cmp : -cmp;
    });

    return _cachedFilteredTracks = List.unmodifiable(filtered);
  }

  /// Danh sách Albums tự động gom từ danh sách bài hát đã lọc.
  List<AlbumGroup> get albums {
    final cached = _cachedAlbums;
    if (cached != null) return cached;

    final grouped = <String, List<Song>>{};
    for (final song in filteredTracks) {
      grouped.putIfAbsent(song.album, () => []).add(song);
    }
    final result = grouped.entries.map((entry) {
      final list = entry.value;
      final coverSong = list.firstWhere(
        (s) => s.coverBytes != null || s.coverAssetPath != null,
        orElse: () => list.first,
      );
      return AlbumGroup(
        name: entry.key,
        artist: list.first.artist,
        songs: list,
        coverAssetPath: coverSong.coverAssetPath,
        coverBytes: coverSong.coverBytes,
      );
    }).toList();

    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return _cachedAlbums = List.unmodifiable(result);
  }

  /// Danh sách Artists tự động gom từ danh sách bài hát đã lọc.
  List<ArtistGroup> get artists {
    final cached = _cachedArtists;
    if (cached != null) return cached;

    final grouped = <String, List<Song>>{};
    for (final song in filteredTracks) {
      grouped.putIfAbsent(song.artist, () => []).add(song);
    }
    final result = grouped.entries.map((entry) {
      final list = entry.value;
      final albumNames = list.map((s) => s.album).toSet();
      final coverSong = list.firstWhere(
        (s) => s.coverBytes != null || s.coverAssetPath != null,
        orElse: () => list.first,
      );
      return ArtistGroup(
        name: entry.key,
        songs: list,
        albumCount: albumNames.length,
        coverAssetPath: coverSong.coverAssetPath,
        coverBytes: coverSong.coverBytes,
      );
    }).toList();

    result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return _cachedArtists = List.unmodifiable(result);
  }

  /// Danh sách Playlists đã lọc theo ô Search hiện tại.
  List<Playlist> get filteredPlaylists {
    final cached = _cachedFilteredPlaylists;
    if (cached != null) return cached;

    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _cachedFilteredPlaylists = playlists;
    return _cachedFilteredPlaylists = List.unmodifiable(
      _playlists
          .where((p) => p.name.toLowerCase().contains(query))
          .toList(),
    );
  }

  /// Nạp dữ liệu đã lưu từ `SharedPreferences`, khôi phục đường dẫn file cục bộ đã import
  /// và kiểm tra quyền bộ nhớ thiết bị.
  Future<void> initialize() async {
    await _loadPersistedData();
    if (_savedFilePaths.isNotEmpty) {
      final restored = await _storageService.loadSongsByPaths(_savedFilePaths);
      if (restored.isNotEmpty) {
        mergeSongs(restored);
        // Giữ lại các đường dẫn thực tế vẫn tồn tại để tránh rác khi người dùng xóa file trên máy
        final validPaths = restored
            .map((s) => s.filePath)
            .whereType<String>()
            .toSet();
        if (validPaths.isNotEmpty &&
            validPaths.length != _savedFilePaths.length) {
          _savedFilePaths
            ..clear()
            ..addAll(validPaths);
          await _saveImportedFilePaths();
        }
      }
    }
    _permissionState = await _storageService.checkPermission();
    _notifyChanged();

    if (_permissionState == StoragePermissionState.granted) {
      await scanDeviceLibrary();
    }
  }

  Future<void> _loadPersistedData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedFavs = prefs.getStringList(_kFavoritesKey);
    if (savedFavs != null) {
      _favoriteIds
        ..clear()
        ..addAll(savedFavs);
    }

    final savedRecents = prefs.getStringList(_kRecentsKey);
    if (savedRecents != null) {
      _recentIds
        ..clear()
        ..addAll(savedRecents);
    }

    final rawPlaylists = prefs.getString(_kPlaylistsKey);
    if (rawPlaylists != null && rawPlaylists.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPlaylists);
        if (decoded is List) {
          _playlists
            ..clear()
            ..addAll(
              decoded
                  .whereType<Map<String, dynamic>>()
                  .map(Playlist.fromJson),
            );
        }
      } catch (_) {
        // Bỏ qua JSON hỏng nếu có
      }
    }

    final isDark = prefs.getBool(_kThemeKey);
    if (isDark != null) {
      themeModeListenable.value = isDark ? ThemeMode.dark : ThemeMode.light;
    }

    _lastPlayedSongId = prefs.getString(_kLastSongIdKey);
    _lastPlayedPositionMs = prefs.getInt(_kLastPositionMsKey) ?? 0;
    _savedShuffle = prefs.getBool(_kShuffleKey) ?? false;
    _savedRepeatIndex = prefs.getInt(_kRepeatKey) ?? 0;

    final savedPaths = prefs.getStringList(_kSavedFilePathsKey);
    if (savedPaths != null) {
      _savedFilePaths
        ..clear()
        ..addAll(savedPaths);
    }
  }

  // --- Bộ lọc, tìm kiếm & sắp xếp ---

  void setCategory(LibraryCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) return;
    _searchQuery = value;
    _notifyChanged();
  }

  void toggleHiResOnly() {
    _hiResOnly = !_hiResOnly;
    _notifyChanged();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    _notifyChanged();
  }

  void clearFilters() {
    _searchQuery = '';
    _hiResOnly = false;
    _favoritesOnly = false;
    _notifyChanged();
  }

  void setSortField(TrackSortField field) {
    if (_sortField == field) {
      _sortAscending = !_sortAscending;
    } else {
      _sortField = field;
      _sortAscending = true;
    }
    _notifyChanged();
  }

  // --- Xin quyền bộ nhớ & quét / nhập file ---

  Future<StoragePermissionState> requestStoragePermissionAndScan() async {
    _permissionState = await _storageService.requestPermission();
    notifyListeners();

    if (_permissionState == StoragePermissionState.granted) {
      await scanDeviceLibrary();
    }
    return _permissionState;
  }

  Future<bool> openDeviceAppSettings() {
    return _storageService.openSystemSettings();
  }

  Future<int> scanDeviceLibrary() async {
    if (_isScanning) return 0;
    _isScanning = true;
    _statusMessage = 'Đang quét nhạc FLAC/MP3 trên thiết bị...';
    notifyListeners();

    try {
      final scanned = await _storageService.scanDeviceAudio();
      final added = mergeSongs(scanned);
      _statusMessage = added > 0
          ? 'Đã thêm $added bài hát từ bộ nhớ thiết bị.'
          : 'Không tìm thấy bài hát mới trong Music/Download.';
      return added;
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  /// Mở hộp thoại chọn file nhạc FLAC/MP3 (và `.lrc`) từ Mac/Chrome hoặc Android.
  Future<int> importFilesFromDevice() async {
    if (isImportingListenable.value) return 0;
    isImportingListenable.value = true;
    notifyListeners();

    try {
      final result = await _importService.pickAudioAndLyricsFiles();
      int updatedLyrics = 0;

      // Gắn file .lrc vừa chọn vào bài hát trùng tên sẵn có trong thư viện
      if (result.lyricsByBaseName.isNotEmpty) {
        for (int i = 0; i < _songs.length; i++) {
          final key = _normalizedSongKey(_songs[i]);
          final matchedLrc = result.lyricsByBaseName[key];
          if (matchedLrc != null) {
            _songs[i] = _songs[i].copyWith(rawLyrics: matchedLrc);
            updatedLyrics++;
          }
        }
      }

      final added = mergeSongs(result.songs);
      await _recordImportedDevicePaths(result.songs);
      if (added > 0 && updatedLyrics > 0) {
        _statusMessage = 'Đã thêm $added bài hát và cập nhật $updatedLyrics lời .lrc.';
      } else if (added > 0) {
        _statusMessage = 'Đã thêm $added bài hát vào SoundRUBY.';
      } else if (updatedLyrics > 0) {
        _statusMessage = 'Đã gắn lời bài hát (.lrc) cho $updatedLyrics bài.';
      }
      return added;
    } finally {
      isImportingListenable.value = false;
      _notifyChanged();
    }
  }

  /// Gộp bài hát mới vào thư viện mà không tạo trùng ID hoặc trùng đường dẫn file;
  /// trả về số bài thực sự mới.
  int mergeSongs(List<Song> incoming) {
    final existingIds = _songs.map((s) => s.id).toSet();
    final existingPaths = _songs
        .where((s) => s.sourceType == SongSourceType.deviceFile)
        .map((s) => s.filePath)
        .whereType<String>()
        .toSet();
    int added = 0;
    for (final song in incoming) {
      final hasDuplicatePath = song.sourceType == SongSourceType.deviceFile &&
          song.filePath != null &&
          existingPaths.contains(song.filePath);
      if (!existingIds.contains(song.id) && !hasDuplicatePath) {
        final internedCover = _internCoverBytes(song.coverBytes);
        _songs.add(
          identical(internedCover, song.coverBytes)
              ? song
              : song.copyWith(coverBytes: internedCover),
        );
        existingIds.add(song.id);
        if (song.sourceType == SongSourceType.deviceFile &&
            song.filePath != null) {
          existingPaths.add(song.filePath!);
        }
        added++;
      }
    }
    if (added > 0) {
      _notifyChanged();
    }
    return added;
  }

  /// Lưu danh sách đường dẫn file cục bộ (Android/IO) đã nhập qua `Add files`
  /// để khi thoát và mở lại ứng dụng vẫn giữ nguyên toàn bộ track mà không copy vào cache.
  Future<void> _recordImportedDevicePaths(List<Song> imported) async {
    bool changed = false;
    for (final song in imported) {
      if (song.sourceType != SongSourceType.deviceFile) continue;
      final path = song.filePath;
      if (path == null || path.isEmpty) continue;
      if (!_savedFilePaths.contains(path)) {
        _savedFilePaths.add(path);
        changed = true;
      }
    }
    if (changed) {
      await _saveImportedFilePaths();
    }
  }

  Future<void> _saveImportedFilePaths() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kSavedFilePathsKey, _savedFilePaths);
  }

  /// Cập nhật thời lượng thực tế sau khi `just_audio` đọc xong file (hữu ích cho MP3/WAV trên Web).
  void updateSongDuration(String songId, Duration duration) {
    if (duration <= Duration.zero) return;
    final idx = _songs.indexWhere((s) => s.id == songId);
    if (idx < 0) return;
    if (_songs[idx].duration == duration) return;
    _songs[idx] = _songs[idx].copyWith(duration: duration);
    _notifyChanged();
  }

  // --- Yêu thích, Playlist, Lịch sử & Giao diện ---

  Future<void> toggleFavorite(String songId) async {
    if (_favoriteIds.contains(songId)) {
      _favoriteIds.remove(songId);
    } else {
      _favoriteIds.add(songId);
    }
    favoritesVersionListenable.value++;
    _notifyChanged();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kFavoritesKey, _favoriteIds.toList());
  }

  bool hasPlaylistWithName(String name, {String? excludeId}) {
    final normalized = name.trim().toLowerCase();
    return _playlists.any(
      (p) => p.id != excludeId && p.name.trim().toLowerCase() == normalized,
    );
  }

  Future<Playlist> createPlaylist(String name, {List<String>? initialSongIds}) async {
    final trimmed = name.trim();
    final playlist = Playlist(
      id: 'pl-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      songIds: List<String>.from(initialSongIds ?? const []),
      createdAt: DateTime.now(),
    );
    _playlists.insert(0, playlist);
    _notifyChanged();
    await _savePlaylists();
    return playlist;
  }

  Future<void> renamePlaylist(String playlistId, String newName) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    _playlists[idx] = _playlists[idx].copyWith(name: newName.trim());
    _notifyChanged();
    await _savePlaylists();
  }

  Future<(Playlist, int)?> deletePlaylist(String playlistId) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return null;
    final removed = _playlists.removeAt(idx);
    _notifyChanged();
    await _savePlaylists();
    return (removed, idx);
  }

  Future<void> restorePlaylist(Playlist playlist, int index) async {
    final safeIndex = index.clamp(0, _playlists.length);
    _playlists.insert(safeIndex, playlist);
    _notifyChanged();
    await _savePlaylists();
  }

  Future<bool> addSongToPlaylist(String playlistId, String songId) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return false;
    final current = _playlists[idx];
    if (current.songIds.contains(songId)) return false;
    _playlists[idx] = current.copyWith(songIds: [...current.songIds, songId]);
    _notifyChanged();
    await _savePlaylists();
    return true;
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final idx = _playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final current = _playlists[idx];
    _playlists[idx] = current.copyWith(
      songIds: current.songIds.where((id) => id != songId).toList(),
    );
    _notifyChanged();
    await _savePlaylists();
  }

  Future<void> recordRecentPlay(String songId) async {
    _recentIds.remove(songId);
    _recentIds.insert(0, songId);
    if (_recentIds.length > 20) {
      _recentIds.removeRange(20, _recentIds.length);
    }
    _notifyChanged();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kRecentsKey, _recentIds);
  }

  Future<void> savePlaybackSnapshot({
    required String? songId,
    required Duration position,
    required bool shuffle,
    required int repeatIndex,
  }) async {
    _lastPlayedSongId = songId;
    _lastPlayedPositionMs = position.inMilliseconds;
    _savedShuffle = shuffle;
    _savedRepeatIndex = repeatIndex;

    final prefs = await SharedPreferences.getInstance();
    if (songId != null) {
      await prefs.setString(_kLastSongIdKey, songId);
    } else {
      await prefs.remove(_kLastSongIdKey);
    }
    await prefs.setInt(_kLastPositionMsKey, _lastPlayedPositionMs);
    await prefs.setBool(_kShuffleKey, shuffle);
    await prefs.setInt(_kRepeatKey, repeatIndex);
  }

  Future<void> setDarkMode(bool enabled) async {
    final nextMode = enabled ? ThemeMode.dark : ThemeMode.light;
    if (themeModeListenable.value == nextMode) return;
    themeModeListenable.value = nextMode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kThemeKey, enabled);
  }

  Future<void> resetUserData() async {
    _favoriteIds.clear();
    _playlists.clear();
    _recentIds.clear();
    _lastPlayedSongId = null;
    _lastPlayedPositionMs = 0;
    favoritesVersionListenable.value++;
    _notifyChanged();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kFavoritesKey);
    await prefs.remove(_kPlaylistsKey);
    await prefs.remove(_kRecentsKey);
    await prefs.remove(_kLastSongIdKey);
    await prefs.remove(_kLastPositionMsKey);
  }

  Future<void> _savePlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_playlists.map((p) => p.toJson()).toList());
    await prefs.setString(_kPlaylistsKey, encoded);
  }

  static String _normalizedSongKey(Song song) {
    final raw = song.filePath ?? song.title;
    final fileName = raw.split(RegExp(r'[/\\]')).last;
    final dot = fileName.lastIndexOf('.');
    final base = dot > 0 ? fileName.substring(0, dot) : fileName;
    return base.trim().toLowerCase();
  }

  @override
  void dispose() {
    themeModeListenable.dispose();
    isImportingListenable.dispose();
    favoritesVersionListenable.dispose();
    super.dispose();
  }
}
