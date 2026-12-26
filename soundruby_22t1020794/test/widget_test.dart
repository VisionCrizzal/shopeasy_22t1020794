import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:soundruby_22t1020794/controllers/audio_player_controller.dart';
import 'package:soundruby_22t1020794/controllers/library_store.dart';
import 'package:soundruby_22t1020794/core/utils/duration_formatter.dart';
import 'package:soundruby_22t1020794/core/utils/flac_header_parser.dart';
import 'package:soundruby_22t1020794/core/utils/lrc_parser.dart';
import 'package:soundruby_22t1020794/core/utils/soundruby_snackbar.dart';
import 'package:soundruby_22t1020794/core/widgets/motion_widgets.dart';
import 'package:soundruby_22t1020794/data/demo_song_catalog.dart';
import 'package:soundruby_22t1020794/main.dart';
import 'package:soundruby_22t1020794/models/lyric_line.dart';
import 'package:soundruby_22t1020794/models/song.dart';
import 'package:soundruby_22t1020794/services/audio_engine.dart';
import 'package:soundruby_22t1020794/services/device_storage_service.dart';
import 'package:soundruby_22t1020794/services/local_file_import_service.dart';
import 'package:soundruby_22t1020794/widgets/lyrics_view.dart';
import 'package:soundruby_22t1020794/widgets/mini_player_bar.dart';
import 'package:soundruby_22t1020794/widgets/queue_panel.dart';

class FakeAudioEngine implements AudioEngine {
  final _posController = StreamController<Duration>.broadcast();
  final _durController = StreamController<Duration?>.broadcast();
  final _playController = StreamController<bool>.broadcast();
  final _completeController = StreamController<void>.broadcast();

  Song? lastLoadedSong;
  Duration lastPosition = Duration.zero;
  bool isPlayingNow = false;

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
    lastLoadedSong = song;
    lastPosition = Duration.zero;
    _durController.add(song.duration);
    return song.duration;
  }

  @override
  Future<void> play() async {
    isPlayingNow = true;
    _playController.add(true);
  }

  @override
  Future<void> pause() async {
    isPlayingNow = false;
    _playController.add(false);
  }

  @override
  Future<void> seek(Duration position) async {
    lastPosition = position;
    _posController.add(position);
  }

  @override
  Future<void> stop() async {
    isPlayingNow = false;
    lastPosition = Duration.zero;
    _playController.add(false);
  }

  @override
  Future<void> dispose() async {
    await _posController.close();
    await _durController.close();
    await _playController.close();
    await _completeController.close();
  }
}

class FakeStorageService implements DeviceStorageService {
  FakeStorageService({
    this.initialState = StoragePermissionState.notApplicable,
    this.scannedSongs = const [],
    this.restorableSongsByPath = const {},
  });

  StoragePermissionState initialState;
  final List<Song> scannedSongs;
  final Map<String, Song> restorableSongsByPath;
  bool settingsOpened = false;

  @override
  Future<StoragePermissionState> checkPermission() async => initialState;

  @override
  Future<StoragePermissionState> requestPermission() async {
    initialState = StoragePermissionState.granted;
    return initialState;
  }

  @override
  Future<bool> openSystemSettings() async {
    settingsOpened = true;
    return true;
  }

  @override
  Future<List<Song>> scanDeviceAudio() async => scannedSongs;

  @override
  Future<List<Song>> loadSongsByPaths(List<String> paths) async {
    return [
      for (final p in paths)
        if (restorableSongsByPath[p] != null) restorableSongsByPath[p]!,
    ];
  }
}

class FakeImportService extends LocalFileImportService {
  FakeImportService(this.result);

  final LocalImportResult result;

  @override
  Future<LocalImportResult> pickAudioAndLyricsFiles() async => result;
}

/// Tạo dữ liệu nhị phân FLAC hợp lệ gồm STREAMINFO (24-bit / 96 kHz) + VORBIS_COMMENT.
Uint8List buildSyntheticFlacBytes({
  int sampleRate = 96000,
  int channels = 2,
  int bitDepth = 24,
  int totalSamples = 96000 * 180,
  Map<String, String> tags = const {
    'TITLE': 'Billie Jean',
    'ARTIST': 'Michael Jackson',
    'ALBUM': 'Thriller',
    'LYRICS': '[00:05.00]She was more like a beauty queen',
  },
}) {
  final out = BytesBuilder();
  out.add(ascii.encode('fLaC'));

  // Block 0: STREAMINFO (34 bytes, not last)
  final streamInfo = Uint8List(34);
  streamInfo[10] = (sampleRate >> 12) & 0xFF;
  streamInfo[11] = (sampleRate >> 4) & 0xFF;
  streamInfo[12] =
      ((sampleRate & 0x0F) << 4) | (((channels - 1) & 0x07) << 1) | (((bitDepth - 1) >> 4) & 0x01);
  streamInfo[13] = (((bitDepth - 1) & 0x0F) << 4) | ((totalSamples >> 32) & 0x0F);
  streamInfo[14] = (totalSamples >> 24) & 0xFF;
  streamInfo[15] = (totalSamples >> 16) & 0xFF;
  streamInfo[16] = (totalSamples >> 8) & 0xFF;
  streamInfo[17] = totalSamples & 0xFF;

  out.add([0x00, 0x00, 0x00, 34]);
  out.add(streamInfo);

  // Block 4: VORBIS_COMMENT (last block: 0x84)
  final vorbis = BytesBuilder();
  final vendor = utf8.encode('SoundRUBY-Test');
  final vendorLen = ByteData(4)..setUint32(0, vendor.length, Endian.little);
  vorbis.add(vendorLen.buffer.asUint8List());
  vorbis.add(vendor);

  final countBytes = ByteData(4)..setUint32(0, tags.length, Endian.little);
  vorbis.add(countBytes.buffer.asUint8List());

  for (final entry in tags.entries) {
    final encoded = utf8.encode('${entry.key}=${entry.value}');
    final lenBytes = ByteData(4)..setUint32(0, encoded.length, Endian.little);
    vorbis.add(lenBytes.buffer.asUint8List());
    vorbis.add(encoded);
  }
  final vorbisBytes = vorbis.takeBytes();
  out.add([
    0x84,
    (vorbisBytes.length >> 16) & 0xFF,
    (vorbisBytes.length >> 8) & 0xFF,
    vorbisBytes.length & 0xFF,
  ]);
  out.add(vorbisBytes);

  return out.takeBytes();
}

const Song _sampleHiResTrack = Song(
  id: 'track-flac-96',
  title: 'Superfly Sister',
  artist: 'Michael Jackson',
  album: 'BLOOD ON THE DANCE FLOOR',
  format: 'FLAC',
  sourceType: SongSourceType.deviceFile,
  sourceUri: 'file:///music/superfly.flac',
  duration: Duration(minutes: 6, seconds: 28),
  bitDepth: 24,
  sampleRate: 96000,
  channels: 2,
  fileSizeBytes: 145000000,
);

const Song _sampleMp3Track = Song(
  id: 'track-mp3-320',
  title: 'Autumn Acoustic',
  artist: 'Indie Coffee',
  album: 'Morning Brew',
  format: 'MP3',
  sourceType: SongSourceType.deviceFile,
  sourceUri: 'file:///music/autumn.mp3',
  duration: Duration(minutes: 3, seconds: 15),
  sampleRate: 44100,
  bitrateKbps: 320,
  fileSizeBytes: 7800000,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Core Parsers & Formatters', () {
    test('FlacHeaderParser đọc đúng 24-bit / 96 kHz, thời lượng và Vorbis tags', () {
      final bytes = buildSyntheticFlacBytes();
      final info = FlacHeaderParser.parse(bytes);

      expect(info, isNotNull);
      expect(info!.sampleRate, 96000);
      expect(info.bitDepth, 24);
      expect(info.channels, 2);
      expect(info.duration, const Duration(seconds: 180));
      expect(info.title, 'Billie Jean');
      expect(info.artist, 'Michael Jackson');
      expect(info.album, 'Thriller');
      expect(info.lyrics, contains('[00:05.00]'));
    });

    test('FlacHeaderParser đọc chính xác file demo assets/audio/ruby_midnight_demo.flac', () {
      final file = File('assets/audio/ruby_midnight_demo.flac');
      expect(file.existsSync(), isTrue);
      final info = FlacHeaderParser.parse(file.readAsBytesSync());

      expect(info, isNotNull);
      expect(info!.bitDepth, 24);
      expect(info.sampleRate, 48000);
      expect(info.channels, 2);
      expect(info.duration?.inSeconds, 24);
      expect(info.title, 'Midnight Ruby (Hi-Res Demo)');
    });

    test('LrcParser phân tích đúng timestamp và tìm đúng dòng đang hát', () {
      const raw = '''
[ti:Demo]
[00:02.50]Câu một bắt đầu
[00:08.00][00:16.00]Điệp khúc lặp lại
''';
      final lines = LrcParser.parse(raw);
      expect(lines.length, 3);
      expect(lines[0].text, 'Câu một bắt đầu');
      expect(lines[1].timestamp, const Duration(seconds: 8));
      expect(lines[2].timestamp, const Duration(seconds: 16));

      expect(LrcParser.findActiveIndex(lines, const Duration(seconds: 1)), -1);
      expect(LrcParser.findActiveIndex(lines, const Duration(seconds: 3)), 0);
      expect(LrcParser.findActiveIndex(lines, const Duration(seconds: 10)), 1);
      expect(LrcParser.findActiveIndex(lines, const Duration(seconds: 17)), 2);
    });

    test('DurationFormatter định dạng đúng thời lượng, kHz, dung lượng và bitrate', () {
      expect(DurationFormatter.format(const Duration(minutes: 4, seconds: 9)), '4:09');
      expect(
        DurationFormatter.format(const Duration(hours: 1, minutes: 2, seconds: 5)),
        '1:02:05',
      );
      expect(DurationFormatter.formatSampleRateKhz(96000), '96');
      expect(DurationFormatter.formatSampleRateKhz(176400), '176.4');
      expect(DurationFormatter.formatSampleRateKhz(44100), '44.1');
      expect(DurationFormatter.formatFileSize(10 * 1024 * 1024), '10.0 MB');
      expect(_sampleHiResTrack.formatLabel, 'FLAC 24/96');
      expect(_sampleHiResTrack.isHiRes, isTrue);
      expect(_sampleMp3Track.isHiRes, isFalse);
    });
  });

  group('LibraryStore & AudioPlayerController Logic', () {
    test('Lọc đồng thời Search + Hi-res only + Favorites và gom nhóm Albums/Artists', () async {
      final store = LibraryStore(
        storageService: FakeStorageService(),
        initialSongs: [
          DemoSongCatalog.demoTrack,
          _sampleHiResTrack,
          _sampleMp3Track,
        ],
      );
      await store.initialize();

      expect(store.filteredTracks.length, 3);
      expect(store.albums.length, 3);
      expect(store.artists.length, 3);

      // Lọc Hi-res only -> bỏ MP3, chỉ giữ 2 bài FLAC 24-bit
      store.toggleHiResOnly();
      expect(store.filteredTracks.length, 2);
      expect(store.filteredTracks.every((s) => s.isHiRes), isTrue);

      // Kết hợp thêm Search
      store.setSearchQuery('michael');
      expect(store.filteredTracks.length, 1);
      expect(store.filteredTracks.first.id, _sampleHiResTrack.id);

      // Kết hợp Favorites only
      store.toggleFavoritesOnly();
      expect(store.filteredTracks, isEmpty);
      await store.toggleFavorite(_sampleHiResTrack.id);
      expect(store.filteredTracks.length, 1);

      // Sort ưu tiên chất lượng Hi-Res cao nhất (FLAC 24/96 lên trước FLAC 24/48 -> MP3)
      store.clearFilters();
      store.setSortField(TrackSortField.quality);
      expect(store.filteredTracks.first.id, _sampleHiResTrack.id);
      expect(store.filteredTracks.last.id, _sampleMp3Track.id);
    });

    test('Lưu và khôi phục bền vững Playlist, Yêu thích, Dark Mode và Resume Snapshot', () async {
      final store1 = LibraryStore(
        storageService: FakeStorageService(),
        initialSongs: [DemoSongCatalog.demoTrack, _sampleHiResTrack],
      );
      await store1.initialize();
      await store1.toggleFavorite(_sampleHiResTrack.id);
      final pl = await store1.createPlaylist(
        'Hi-Res Đêm Khuya',
        initialSongIds: [_sampleHiResTrack.id],
      );
      expect(store1.themeMode, ThemeMode.light);
      await store1.setDarkMode(true);
      await store1.savePlaybackSnapshot(
        songId: _sampleHiResTrack.id,
        position: const Duration(seconds: 42),
        shuffle: true,
        repeatIndex: PlaybackRepeatMode.all.index,
      );

      // Khởi tạo lại store mới đọc từ cùng SharedPreferences
      final store2 = LibraryStore(
        storageService: FakeStorageService(),
        initialSongs: [DemoSongCatalog.demoTrack, _sampleHiResTrack],
      );
      await store2.initialize();

      expect(store2.isFavorite(_sampleHiResTrack.id), isTrue);
      expect(store2.playlists.length, 1);
      expect(store2.playlists.first.id, pl.id);
      expect(store2.playlists.first.name, 'Hi-Res Đêm Khuya');
      expect(store2.themeMode, ThemeMode.dark);
      expect(store2.lastPlayedSongId, _sampleHiResTrack.id);
      expect(store2.lastPlayedPosition, const Duration(seconds: 42));
      expect(store2.savedShuffle, isTrue);
    });

    test('AudioPlayerController xử lý Queue (Play Next, Add to Queue, Reorder, Clear)', () async {
      final store = LibraryStore(
        storageService: FakeStorageService(),
        initialSongs: [
          DemoSongCatalog.demoTrack,
          _sampleHiResTrack,
          _sampleMp3Track,
        ],
      );
      final engine = FakeAudioEngine();
      final controller = AudioPlayerController(
        libraryStore: store,
        engine: engine,
      );

      await controller.playSong(
        DemoSongCatalog.demoTrack,
        queue: [DemoSongCatalog.demoTrack, _sampleMp3Track],
      );
      expect(controller.currentSong?.id, DemoSongCatalog.demoSongId);
      expect(controller.isPlaying, isTrue);

      // Play Next chèn ngay sau vị trí hiện tại (index 1)
      controller.playNext(_sampleHiResTrack);
      expect(controller.queue.map((s) => s.id).toList(), [
        DemoSongCatalog.demoSongId,
        _sampleHiResTrack.id,
        _sampleMp3Track.id,
      ]);

      // Kéo bài cuối (index 2) lên vị trí đầu (index 0)
      controller.reorderQueue(2, 0);
      expect(controller.queue.first.id, _sampleMp3Track.id);
      expect(controller.currentSong?.id, DemoSongCatalog.demoSongId);
      expect(controller.currentIndex, 1);

      await controller.clearQueue();
      expect(controller.queue, isEmpty);
      expect(controller.hasTrack, isFalse);

      controller.dispose();
    });

    test('Chuyển từ bài mặc định (0:24) sang bài FLAC Hi-Res mới cập nhật đúng source, duration và trạng thái đang phát', () async {
      final store = LibraryStore(
        storageService: FakeStorageService(),
        initialSongs: [DemoSongCatalog.demoTrack, _sampleHiResTrack],
      );
      await store.initialize();
      final engine = FakeAudioEngine();
      final controller = AudioPlayerController(
        libraryStore: store,
        engine: engine,
      );

      await controller.restoreLastPlayback();
      expect(engine.lastLoadedSong?.id, DemoSongCatalog.demoSongId);
      expect(controller.duration, const Duration(seconds: 24));

      // Chuyển sang phát bài FLAC Hi-Res 6:28 mới thêm vào
      await controller.playQueue(
        [DemoSongCatalog.demoTrack, _sampleHiResTrack],
        startIndex: 1,
      );
      expect(engine.lastLoadedSong?.id, _sampleHiResTrack.id);
      expect(controller.currentSong?.title, 'Superfly Sister');
      expect(controller.duration, const Duration(minutes: 6, seconds: 28));
      expect(controller.isPlaying, isTrue);
      expect(controller.isLoading, isFalse);

      controller.dispose();
    });
  });

  group('SoundRUBY UI Widget Tests', () {
    testWidgets(
      'Hiển thị đủ 4 Categories BitSpring (Albums, Artists, Tracks, Playlists), Queue và Mini Player trên Web rộng không tràn',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: [DemoSongCatalog.demoTrack, _sampleHiResTrack],
        );
        await store.initialize();
        final engine = FakeAudioEngine();
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: engine,
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          SoundRubyApp(libraryStore: store, audioController: controller),
        );
        await tester.pumpAndSettle();

        expect(find.text('SoundRUBY'), findsOneWidget);
        expect(find.text('Albums'), findsOneWidget);
        expect(find.text('Artists'), findsOneWidget);
        expect(find.text('Tracks'), findsOneWidget);
        expect(find.text('Playlists'), findsOneWidget);
        expect(find.text('Hi-res only'), findsOneWidget);
        expect(find.text('Queue'), findsOneWidget);
        expect(find.text('Add files'), findsOneWidget);
        expect(find.text('FLAC 24/96'), findsWidgets);

        // Chuyển tab Albums -> Artists -> Playlists
        await tester.tap(find.text('Albums'));
        await tester.pumpAndSettle();
        expect(find.text('Midnight Sessions Vol. 1'), findsOneWidget);

        await tester.tap(find.text('Artists'));
        await tester.pumpAndSettle();
        expect(find.text('Michael Jackson'), findsOneWidget);

        await tester.tap(find.text('Playlists'));
        await tester.pumpAndSettle();
        expect(find.text('Bài hát yêu thích'), findsOneWidget);
      },
    );

    testWidgets(
      'Tạo Playlist kiểm tra Validator tiếng Việt, xóa kèm Hoàn tác và chạy gọn trên Mobile 390x844',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final storage = FakeStorageService(
          initialState: StoragePermissionState.denied,
        );
        final store = LibraryStore(
          storageService: storage,
          initialSongs: [DemoSongCatalog.demoTrack],
        );
        await store.initialize();
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: FakeAudioEngine(),
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          SoundRubyApp(libraryStore: store, audioController: controller),
        );
        await tester.pumpAndSettle();

        // Banner xin quyền bộ nhớ xuất hiện khi quyền đang bị từ chối trên Android
        expect(find.text('Cấp quyền'), findsOneWidget);

        // Chuyển sang Playlists và mở hộp thoại tạo Playlist
        await tester.ensureVisible(find.text('Playlists'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Playlists'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Tạo Playlist'));
        await tester.pumpAndSettle();

        // Bấm Tạo mới khi bỏ trống -> báo lỗi Validator tiếng Việt
        await tester.tap(find.text('Tạo mới'));
        await tester.pumpAndSettle();
        expect(find.text('Vui lòng nhập tên Playlist'), findsOneWidget);

        // Nhập tên hợp lệ và lưu
        await tester.enterText(find.byType(TextFormField), 'FLAC Cuối Tuần');
        await tester.tap(find.text('Tạo mới'));
        await tester.pumpAndSettle();
        // Đợi SnackBar tạo thành công ẩn bớt và cuộn thẻ Playlist lên rõ phía trên MiniPlayer
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        await tester.drag(find.byType(ListView).first, const Offset(0, -280));
        await tester.pumpAndSettle();
        expect(find.text('FLAC Cuối Tuần'), findsOneWidget);

        // Xóa Playlist và nhấn Hoàn tác
        await tester.tap(find.byTooltip('Xóa Playlist'));
        await tester.pumpAndSettle();
        expect(find.text('FLAC Cuối Tuần'), findsNothing);
        expect(find.text('Hoàn tác'), findsOneWidget);

        await tester.tap(find.text('Hoàn tác'));
        await tester.pumpAndSettle();
        expect(find.text('FLAC Cuối Tuần'), findsOneWidget);
      },
    );

    testWidgets(
      'Mở Now Playing hiển thị Lyrics đồng bộ, Audio Info kỹ thuật và Cài đặt Hủy xóa dữ liệu an toàn',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: [DemoSongCatalog.demoTrack],
        );
        await store.initialize();
        await store.toggleFavorite(DemoSongCatalog.demoSongId);
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: FakeAudioEngine(),
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          SoundRubyApp(libraryStore: store, audioController: controller),
        );
        await tester.pumpAndSettle();

        // Chuyển sang Now Playing
        await tester.tap(find.text('Now Playing'));
        await tester.pumpAndSettle();
        expect(find.text('Lời bài hát (Lyrics)'), findsOneWidget);
        expect(find.text('Ánh đèn thành phố dần trôi về khuya'), findsOneWidget);

        // Mở bảng Audio Info
        await tester.tap(find.text('Audio Info'));
        await tester.pumpAndSettle();
        expect(find.text('Hi-Res Lossless Audio'), findsOneWidget);
        expect(find.text('FLAC · 24-bit / 48 kHz'), findsWidgets);
        Navigator.of(tester.element(find.text('Hi-Res Lossless Audio'))).pop();
        await tester.pumpAndSettle();

        // Chuyển sang Settings kiểm tra AlertDialog Hủy không xóa dữ liệu
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Đặt lại Playlist & Yêu thích'),
          200,
        );
        await tester.tap(find.text('Đặt lại Playlist & Yêu thích'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hủy'));
        await tester.pumpAndSettle();
        expect(store.isFavorite(DemoSongCatalog.demoSongId), isTrue);
      },
    );

    testWidgets(
      'Bật Lyrics trên Mobile tự động mở rộng khung lời bài hát và hạ gọn cụm điều khiển xuống đáy',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: [DemoSongCatalog.demoTrack],
        );
        await store.initialize();
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: FakeAudioEngine(),
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          SoundRubyApp(libraryStore: store, audioController: controller),
        );
        await tester.pumpAndSettle();

        // Trên Library có logo SoundRUBY; sang Now Playing tự động ẩn logo SoundRUBY và không còn nút Hẹn giờ
        expect(find.text('SoundRUBY'), findsOneWidget);
        await tester.tap(find.text('Now Playing'));
        await tester.pumpAndSettle();
        expect(find.text('SoundRUBY'), findsNothing);
        expect(find.text('Hẹn giờ'), findsNothing);
        await tester.tap(find.text('Lyrics'));
        await tester.pumpAndSettle();

        final lyricsBoxFinder = find.byKey(
          const ValueKey('mobile_expanded_lyrics_box'),
        );
        expect(lyricsBoxFinder, findsOneWidget);
        final lyricsSize = tester.getSize(lyricsBoxFinder);
        // Trước đây cố định 290px; nay tự mở rộng chiếm toàn bộ vùng trống phía trên (> 400px trên 844px)
        expect(lyricsSize.height, greaterThan(400));
        expect(find.text('Ánh đèn thành phố dần trôi về khuya'), findsOneWidget);
      },
    );

    testWidgets(
      'LyricsView dài 50 câu tự cuộn giữ câu đang hát nằm trọn trong vùng hiển thị, không bị cắt ở mép trên',
      (WidgetTester tester) async {
        final longLines = List<LyricLine>.generate(
          50,
          (i) => LyricLine(
            timestamp: Duration(seconds: i * 4),
            text: i.isEven
                ? 'Câu hát ngắn số $i'
                : 'Câu hát dài hơn để xuống 2 dòng khi hiển thị trên màn hình nhỏ số $i',
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 340,
                height: 420,
                child: LyricsView(
                  lines: longLines,
                  position: const Duration(seconds: 120), // Dòng index 30
                  onSeek: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final boxRect = tester.getRect(find.byType(LyricsView));
        final activeLineRect = tester.getRect(find.text('Câu hát ngắn số 30'));

        // Dòng đang hát phải nằm trọn vẹn bên trong khung LyricsView (không bị trôi lên trên mép trên)
        expect(activeLineRect.top, greaterThanOrEqualTo(boxRect.top + 40));
        expect(activeLineRect.bottom, lessThanOrEqualTo(boxRect.bottom - 40));
      },
    );

    testWidgets(
      'SnackBar có nút hành động tự đẩy lên trên MiniPlayerBar và tự động ẩn sau thời gian nhất định',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: [DemoSongCatalog.demoTrack],
        );
        await store.initialize();
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: FakeAudioEngine(),
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          SoundRubyApp(libraryStore: store, audioController: controller),
        );
        await tester.pumpAndSettle();

        // Đang ở Library và có MiniPlayerBar -> hiển thị SnackBar kèm nút "Phát ngay"
        final messenger = ScaffoldMessenger.of(
          tester.element(find.byType(Scaffold).first),
        );
        showSoundRubySnackBar(
          messenger,
          message: 'Đã thêm 1 bài hát vào SoundRUBY.',
          actionLabel: 'Phát ngay',
          onAction: () {},
        );
        await tester.pumpAndSettle();

        expect(find.text('Đã thêm 1 bài hát vào SoundRUBY.'), findsOneWidget);
        expect(find.text('Phát ngay'), findsOneWidget);

        // Thẻ SnackBar phải nằm hẳn phía trên thẻ MiniPlayerBar (không che khuất)
        final snackCardRect = tester.getRect(
          find
              .ancestor(
                of: find.text('Đã thêm 1 bài hát vào SoundRUBY.'),
                matching: find.byType(Material),
              )
              .first,
        );
        final miniPlayerCardRect = tester.getRect(
          find
              .descendant(
                of: find.byType(MiniPlayerBar),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(snackCardRect.bottom, lessThanOrEqualTo(miniPlayerCardRect.top));

        // Đợi qua 4 giây -> SnackBar có action vẫn phải tự động ẩn (persist: false)
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Đã thêm 1 bài hát vào SoundRUBY.'), findsNothing);

        // Chuyển sang Now Playing (không có MiniPlayerBar) -> SnackBar hạ thấp về vị trí bình thường
        await tester.tap(find.text('Now Playing'));
        await tester.pumpAndSettle();
        expect(find.byType(MiniPlayerBar), findsNothing);

        showSoundRubySnackBar(
          messenger,
          message: 'Thông báo ở Now Playing',
        );
        await tester.pumpAndSettle();

        final lowerSnackRect = tester.getRect(
          find
              .ancestor(
                of: find.text('Thông báo ở Now Playing'),
                matching: find.byType(Material),
              )
              .first,
        );
        expect(lowerSnackRect.bottom, greaterThan(snackCardRect.bottom + 60));
      },
    );

    test(
      'Tối ưu hiệu năng: positionStream không kích hoạt notifyListeners toàn app và mergeSongs gộp chung coverBytes trùng nhau',
      () async {
        final sharedCover1 = Uint8List.fromList(List<int>.generate(64, (i) => i));
        final sharedCover2 = Uint8List.fromList(List<int>.generate(64, (i) => i));
        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: const [],
        );
        await store.initialize();

        store.mergeSongs([
          Song(
            id: 'trk-a',
            title: 'Track A',
            artist: 'Michael Jackson',
            album: 'Thriller',
            format: 'FLAC',
            sourceType: SongSourceType.deviceFile,
            sourceUri: 'file:///music/a.flac',
            duration: const Duration(minutes: 4),
            bitDepth: 24,
            sampleRate: 96000,
            coverBytes: sharedCover1,
          ),
          Song(
            id: 'trk-b',
            title: 'Track B',
            artist: 'Michael Jackson',
            album: 'Thriller',
            format: 'FLAC',
            sourceType: SongSourceType.deviceFile,
            sourceUri: 'file:///music/b.flac',
            duration: const Duration(minutes: 4),
            bitDepth: 24,
            sampleRate: 96000,
            coverBytes: sharedCover2,
          ),
        ]);

        // 2 bài chung bìa album phải trỏ về đúng 1 tham chiếu Uint8List để chia sẻ ImageCache
        expect(
          identical(store.allSongs[0].coverBytes, store.allSongs[1].coverBytes),
          isTrue,
        );
        // Bộ đệm filteredTracks trả về cùng instance khi dữ liệu chưa đổi
        expect(identical(store.filteredTracks, store.filteredTracks), isTrue);

        final engine = FakeAudioEngine();
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: engine,
        );
        await controller.playSong(store.allSongs.first);

        int controllerNotifications = 0;
        int positionNotifications = 0;
        controller.addListener(() => controllerNotifications++);
        controller.positionListenable.addListener(() => positionNotifications++);

        engine._posController.add(const Duration(seconds: 1));
        engine._posController.add(const Duration(seconds: 2));
        await Future<void>.delayed(Duration.zero);

        expect(positionNotifications, 2);
        expect(controllerNotifications, 0);
        expect(controller.position, const Duration(seconds: 2));

        controller.dispose();
      },
    );

    testWidgets(
      'QueuePanel hiển thị số thứ tự 2 chữ số trên 1 dòng và mở chi tiết Playlist giữ nguyên Queue + MiniPlayerBar đồng bộ',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final manySongs = List<Song>.generate(
          15,
          (i) => Song(
            id: 'mj-$i',
            title: 'Track ${i + 1}',
            artist: 'Michael Jackson',
            album: 'Thriller',
            format: 'FLAC',
            sourceType: SongSourceType.deviceFile,
            sourceUri: 'file:///music/mj_$i.flac',
            duration: const Duration(minutes: 4, seconds: 10),
            bitDepth: 24,
            sampleRate: 96000,
          ),
        );

        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: manySongs,
        );
        await store.initialize();
        await store.createPlaylist(
          'Kiểm tra sd',
          initialSongIds: ['mj-0', 'mj-1'],
        );

        final controller = AudioPlayerController(
          libraryStore: store,
          engine: FakeAudioEngine(),
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          SoundRubyApp(libraryStore: store, audioController: controller),
        );
        await tester.pumpAndSettle();

        // Số thứ tự 2 chữ số (vd: '12') trong QueuePanel không bị xuống dòng thành '1\n2'
        final queueNumber12 = find.descendant(
          of: find.byType(QueuePanel),
          matching: find.text('12'),
        );
        await tester.scrollUntilVisible(
          queueNumber12,
          120,
          scrollable: find
              .descendant(
                of: find.byType(QueuePanel),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        final number12Rect = tester.getRect(queueNumber12);
        expect(number12Rect.height, lessThan(24));

        // Chuyển sang Playlists và mở 'Kiểm tra sd' ngay trong khung đồng bộ với Library
        await tester.tap(find.text('Playlists'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Kiểm tra sd'));
        await tester.pumpAndSettle();

        // Giữ nguyên cột Queue, MiniPlayerBar, nút Đổi tên và tiêu đề bảng '#' đồng bộ như ảnh Library
        expect(find.byType(QueuePanel), findsOneWidget);
        expect(find.byType(MiniPlayerBar), findsOneWidget);
        expect(find.text('Phát tất cả'), findsOneWidget);
        expect(find.text('Đổi tên'), findsOneWidget);
        expect(find.text('#'), findsOneWidget);

        // Bấm quay lại Playlists
        await tester.tap(find.text('Playlists'));
        await tester.pumpAndSettle();
        expect(find.text('Tạo Playlist'), findsOneWidget);
      },
    );

    test(
      'Android lưu đường dẫn file đã Add files qua SharedPreferences và tự khôi phục khi mở lại app không trùng lặp',
      () async {
        const savedPath = '/storage/emulated/0/FLAC/Whatever Happens.flac';
        const importedSong = Song(
          id: 'import:whatever:12345',
          title: 'Whatever Happens',
          artist: 'Michael Jackson',
          album: 'Invincible',
          format: 'FLAC',
          sourceType: SongSourceType.deviceFile,
          sourceUri: 'file://$savedPath',
          duration: Duration(minutes: 4, seconds: 56),
          bitDepth: 24,
          sampleRate: 96000,
          filePath: savedPath,
        );

        final store1 = LibraryStore(
          storageService: FakeStorageService(
            restorableSongsByPath: const {savedPath: importedSong},
          ),
          importService: FakeImportService(
            const LocalImportResult(
              songs: [importedSong],
              lyricsByBaseName: {},
            ),
          ),
          initialSongs: [DemoSongCatalog.demoTrack],
        );
        await store1.initialize();
        final added = await store1.importFilesFromDevice();
        expect(added, 1);

        // Mô phỏng thoát app mở lại: store2 tự khôi phục đúng track theo đường dẫn đã lưu
        // và không tạo bản trùng kể cả khi scanDeviceAudio trả về cùng đường dẫn file
        final store2 = LibraryStore(
          storageService: FakeStorageService(
            initialState: StoragePermissionState.granted,
            restorableSongsByPath: const {savedPath: importedSong},
            scannedSongs: [
              Song(
                id: 'device:other_hash:12345',
                title: 'Whatever Happens',
                artist: 'Michael Jackson',
                album: 'Invincible',
                format: 'FLAC',
                sourceType: SongSourceType.deviceFile,
                sourceUri: 'file://$savedPath',
                duration: const Duration(minutes: 4, seconds: 56),
                bitDepth: 24,
                sampleRate: 96000,
                filePath: savedPath,
              ),
            ],
          ),
          initialSongs: [DemoSongCatalog.demoTrack],
        );
        await store2.initialize();

        expect(store2.allSongs.length, 2);
        expect(store2.findSongById('import:whatever:12345')?.title, 'Whatever Happens');
      },
    );

    test(
      'FlacHeaderParser.findMetadataEndOffset dừng đúng cuối metadata FLAC, không đọc thừa khung audio',
      () {
        final headerOnly = buildSyntheticFlacBytes();
        // Gắn thêm 500 KB dữ liệu audio giả sau metadata
        final withAudioPayload = Uint8List(headerOnly.length + 512 * 1024)
          ..setRange(0, headerOnly.length, headerOnly);

        expect(
          FlacHeaderParser.findMetadataEndOffset(withAudioPayload),
          headerOnly.length,
        );
        // Thiếu byte metadata cuối -> trả về null để tiếp tục đọc stream
        expect(
          FlacHeaderParser.findMetadataEndOffset(
            Uint8List.sublistView(headerOnly, 0, headerOnly.length - 5),
          ),
          isNull,
        );
      },
    );

    testWidgets(
      'Debounce 120ms ô Search, nút Tim & PressableScale phản hồi đúng và tôn trọng disableAnimations',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        final store = LibraryStore(
          storageService: FakeStorageService(),
          initialSongs: [DemoSongCatalog.demoTrack, _sampleHiResTrack],
        );
        await store.initialize();
        final controller = AudioPlayerController(
          libraryStore: store,
          engine: FakeAudioEngine(),
        );
        await controller.restoreLastPlayback();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(1280, 800),
              disableAnimations: true,
            ),
            child: SoundRubyApp(libraryStore: store, audioController: controller),
          ),
        );
        await tester.pumpAndSettle();

        // Gõ vào ô Search -> trước 120ms chưa kích hoạt lọc thừa, sau 150ms lọc đúng 1 bài
        await tester.enterText(find.byType(TextField).first, 'Superfly');
        await tester.pump(const Duration(milliseconds: 50));
        expect(store.searchQuery, isEmpty);

        await tester.pump(const Duration(milliseconds: 100));
        await tester.pumpAndSettle();
        expect(store.searchQuery, 'Superfly');
        expect(store.filteredTracks.length, 1);

        // Thả tim trên TrackRowTile dùng AnimatedFavoriteIconButton
        expect(find.byType(AnimatedFavoriteIconButton), findsWidgets);
        await tester.tap(find.byType(AnimatedFavoriteIconButton).first);
        await tester.pumpAndSettle();
        expect(store.isFavorite(_sampleHiResTrack.id), isTrue);

        // Chuyển sang Now Playing -> MiniPlayerBar unmount sạch qua AnimatedMiniPlayerSlot
        await tester.tap(find.text('Now Playing'));
        await tester.pumpAndSettle();
        expect(find.byType(MiniPlayerBar), findsNothing);
        expect(find.byType(PressableScale), findsWidgets);
      },
    );
  });
}
