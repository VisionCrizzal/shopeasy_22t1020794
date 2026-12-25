import 'dart:io';
import 'dart:typed_data';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';

import '../core/utils/flac_header_parser.dart';
import 'file_metadata_result.dart';

/// Đọc metadata đầy đủ cho file nhạc cục bộ trên Android/macOS bằng `audio_metadata_reader`
/// kết hợp `FlacHeaderParser` để lấy chính xác `bitDepth` và `sampleRate` của FLAC Hi-Res.
Future<FileMetadataResult?> readAudioFileMetadata(String filePath) async {
  final file = File(filePath);
  if (!await file.exists()) return null;

  FlacParsedInfo? flacInfo;
  if (filePath.toLowerCase().endsWith('.flac')) {
    try {
      final headerBytes = await _readLeadingBytes(file, maxBytes: 4 * 1024 * 1024);
      flacInfo = FlacHeaderParser.parse(headerBytes, includePicture: true);
    } catch (_) {
      flacInfo = null;
    }
  }

  AudioMetadata? meta;
  try {
    meta = readMetadata(file, getImage: flacInfo?.coverBytes == null);
  } catch (_) {
    meta = null;
  }

  Uint8List? coverBytes = flacInfo?.coverBytes;
  if (coverBytes == null && meta != null && meta.pictures.isNotEmpty) {
    coverBytes = meta.pictures.first.bytes;
  }

  final rawBitrate = meta?.bitrate;
  final bitrateKbps = rawBitrate != null && rawBitrate > 0
      ? (rawBitrate > 10000 ? (rawBitrate / 1000).round() : rawBitrate)
      : null;

  return FileMetadataResult(
    title: _nonEmpty(meta?.title) ?? _nonEmpty(flacInfo?.title),
    artist: _nonEmpty(meta?.artist) ?? _nonEmpty(flacInfo?.artist),
    album: _nonEmpty(meta?.album) ?? _nonEmpty(flacInfo?.album),
    duration: meta?.duration ?? flacInfo?.duration,
    sampleRate: flacInfo?.sampleRate ?? meta?.sampleRate,
    bitDepth: flacInfo?.bitDepth,
    channels: flacInfo?.channels,
    bitrateKbps: bitrateKbps,
    lyrics: _nonEmpty(meta?.lyrics) ?? _nonEmpty(flacInfo?.lyrics),
    coverBytes: coverBytes,
  );
}

/// Tìm và đọc file `.lrc` cùng tên nằm cạnh file nhạc (ví dụ `song.flac` -> `song.lrc`).
Future<String?> readSiblingLrcFile(String audioFilePath) async {
  final dot = audioFilePath.lastIndexOf('.');
  if (dot <= 0) return null;
  final lrcPath = '${audioFilePath.substring(0, dot)}.lrc';
  final lrcFile = File(lrcPath);
  if (!await lrcFile.exists()) return null;
  try {
    return await lrcFile.readAsString();
  } catch (_) {
    return null;
  }
}

Future<Uint8List> _readLeadingBytes(File file, {required int maxBytes}) async {
  final raf = await file.open();
  try {
    final len = await raf.length();
    final toRead = len < maxBytes ? len : maxBytes;
    return await raf.read(toRead);
  } finally {
    await raf.close();
  }
}

String? _nonEmpty(String? value) {
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}
