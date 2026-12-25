import '../models/song.dart';

/// 1 bài demo Hi-Res FLAC 24-bit/48 kHz nhúng sẵn trong `assets/audio/`
/// giúp SoundRUBY chạy thử và phát nhạc thật ngay từ lần mở đầu tiên.
class DemoSongCatalog {
  DemoSongCatalog._();

  static const String demoSongId = 'demo-midnight-ruby';

  static const String defaultDemoLyrics = '''
[00:00.00]SoundRUBY — Hi-Res Audio Demo
[00:03.00]24-bit / 48 kHz FLAC Lossless
[00:06.00]Ánh đèn thành phố dần trôi về khuya
[00:10.00]Từng hợp âm ấm vang lên thật khẽ
[00:14.00]Nhạc offline mượt mà cả Web lẫn Android
[00:18.00]Chạm Add files để thêm kho nhạc FLAC của bạn
[00:21.50]SoundRUBY • Lossless Offline Player
''';

  static const Song demoTrack = Song(
    id: demoSongId,
    title: 'Midnight Ruby (Hi-Res Demo)',
    artist: 'SoundRUBY Studio',
    album: 'Midnight Sessions Vol. 1',
    format: 'FLAC',
    sourceType: SongSourceType.asset,
    sourceUri: 'assets/audio/ruby_midnight_demo.flac',
    duration: Duration(seconds: 24),
    bitDepth: 24,
    sampleRate: 48000,
    channels: 2,
    fileSizeBytes: 1468006,
    coverAssetPath: 'assets/covers/ruby_midnight_cover.png',
    lyricsAssetPath: 'assets/audio/ruby_midnight_demo.lrc',
    rawLyrics: defaultDemoLyrics,
    filePath: 'assets/audio/ruby_midnight_demo.flac',
  );
}
