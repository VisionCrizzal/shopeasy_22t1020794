import 'dart:typed_data';

import '../core/utils/duration_formatter.dart';

/// Nguồn phát của bài hát trong SoundRUBY.
enum SongSourceType {
  asset,
  deviceFile,
  webBlob,
}

/// Mô hình đại diện cho 1 bài hát (nhúng sẵn, quét từ bộ nhớ Android, hoặc nhập từ máy).
class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.format,
    required this.sourceType,
    required this.sourceUri,
    this.duration = Duration.zero,
    this.bitDepth,
    this.sampleRate,
    this.channels,
    this.fileSizeBytes,
    this.bitrateKbps,
    this.coverAssetPath,
    this.coverBytes,
    this.rawLyrics,
    this.lyricsAssetPath,
    this.filePath,
  });

  final String id;
  final String title;
  final String artist;
  final String album;

  /// Tên định dạng in hoa (ví dụ: `FLAC`, `MP3`, `WAV`, `M4A`, `OGG`, `AAC`).
  final String format;

  final SongSourceType sourceType;

  /// Đường dẫn asset (`assets/audio/...`), đường dẫn file cục bộ, hoặc `blob:` URL trên Web.
  final String sourceUri;

  final Duration duration;
  final int? bitDepth;
  final int? sampleRate;
  final int? channels;
  final int? fileSizeBytes;
  final int? bitrateKbps;
  final String? coverAssetPath;
  final Uint8List? coverBytes;
  final String? rawLyrics;
  final String? lyricsAssetPath;
  final String? filePath;

  /// Chuẩn Hi-Res Lossless: định dạng không nén (FLAC/WAV) và >= 24-bit hoặc > 44.1 kHz.
  bool get isHiRes {
    final upper = format.toUpperCase();
    final isLossless = upper == 'FLAC' || upper == 'WAV';
    if (!isLossless) return false;
    final highBit = (bitDepth ?? 0) >= 24;
    final highRate = (sampleRate ?? 0) > 44100;
    return highBit || highRate;
  }

  /// Nhãn định dạng kiểu BitSpring (vd: `FLAC 24/96`, `FLAC 24/176.4`, `FLAC 16/44.1`, `MP3`).
  String get formatLabel {
    final upper = format.toUpperCase();
    if (bitDepth != null && sampleRate != null && sampleRate! > 0) {
      final khz = DurationFormatter.formatSampleRateKhz(sampleRate!);
      return '$upper $bitDepth/$khz';
    }
    if (sampleRate != null && sampleRate! > 0) {
      final khz = DurationFormatter.formatSampleRateKhz(sampleRate!);
      return '$upper ${khz}kHz';
    }
    return upper;
  }

  /// Thông số chi tiết cho màn hình Now Playing & Audio Info (vd: `24-bit / 48 kHz`).
  String get technicalSpecsLabel {
    final parts = <String>[];
    if (bitDepth != null) parts.add('$bitDepth-bit');
    if (sampleRate != null && sampleRate! > 0) {
      parts.add('${DurationFormatter.formatSampleRateKhz(sampleRate!)} kHz');
    }
    if (parts.isEmpty) return format.toUpperCase();
    return '${format.toUpperCase()} · ${parts.join(' / ')}';
  }

  int? get effectiveBitrateKbps =>
      bitrateKbps ??
      DurationFormatter.estimateBitrateKbps(
        fileSizeBytes: fileSizeBytes,
        duration: duration,
      );

  /// Điểm ưu tiên chất lượng dùng cho tính năng Sort "Ưu tiên Hi-Res".
  int get qualityRank {
    final losslessBonus =
        (format.toUpperCase() == 'FLAC' || format.toUpperCase() == 'WAV')
            ? 10000000
            : 0;
    final bitScore = (bitDepth ?? 16) * 100000;
    final rateScore = sampleRate ?? 44100;
    return losslessBonus + bitScore + rateScore;
  }

  Song copyWith({
    String? title,
    String? artist,
    String? album,
    Duration? duration,
    int? bitDepth,
    int? sampleRate,
    int? channels,
    int? fileSizeBytes,
    int? bitrateKbps,
    String? coverAssetPath,
    Uint8List? coverBytes,
    String? rawLyrics,
    String? lyricsAssetPath,
    String? filePath,
  }) {
    return Song(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      format: format,
      sourceType: sourceType,
      sourceUri: sourceUri,
      duration: duration ?? this.duration,
      bitDepth: bitDepth ?? this.bitDepth,
      sampleRate: sampleRate ?? this.sampleRate,
      channels: channels ?? this.channels,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      bitrateKbps: bitrateKbps ?? this.bitrateKbps,
      coverAssetPath: coverAssetPath ?? this.coverAssetPath,
      coverBytes: coverBytes ?? this.coverBytes,
      rawLyrics: rawLyrics ?? this.rawLyrics,
      lyricsAssetPath: lyricsAssetPath ?? this.lyricsAssetPath,
      filePath: filePath ?? this.filePath,
    );
  }
}
