import 'dart:typed_data';

/// Dữ liệu tag đọc được từ file âm thanh trên thiết bị (Android / Desktop).
class FileMetadataResult {
  const FileMetadataResult({
    this.title,
    this.artist,
    this.album,
    this.duration,
    this.sampleRate,
    this.bitDepth,
    this.channels,
    this.bitrateKbps,
    this.lyrics,
    this.coverBytes,
  });

  final String? title;
  final String? artist;
  final String? album;
  final Duration? duration;
  final int? sampleRate;
  final int? bitDepth;
  final int? channels;
  final int? bitrateKbps;
  final String? lyrics;
  final Uint8List? coverBytes;
}
