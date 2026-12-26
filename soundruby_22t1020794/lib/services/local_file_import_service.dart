import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/flac_header_parser.dart';
import '../models/song.dart';
import 'metadata_helper.dart';

/// Kết quả nhập nhạc và file lời `.lrc` từ máy tính (Mac/Chrome) hoặc điện thoại Android.
class LocalImportResult {
  const LocalImportResult({
    required this.songs,
    required this.lyricsByBaseName,
  });

  final List<Song> songs;
  final Map<String, String> lyricsByBaseName;

  bool get isEmpty => songs.isEmpty && lyricsByBaseName.isEmpty;
}

/// Dịch vụ chọn file nhạc Hi-Res (`.flac`, `.mp3`, `.wav`, `.m4a`, `.aac`, `.ogg`)
/// và file lời `.lrc` qua `file_picker` (hỗ trợ cả Web lẫn Android).
class LocalFileImportService {
  static const List<String> allowedExtensions = [
    'flac',
    'mp3',
    'wav',
    'm4a',
    'aac',
    'ogg',
    'lrc',
  ];

  static const Set<String> audioExtensions = {
    'flac',
    'mp3',
    'wav',
    'm4a',
    'aac',
    'ogg',
  };

  /// Mở hộp thoại chọn nhiều file và trích xuất metadata (bao gồm `FLAC 24/96`, bìa album, lời bài hát).
  Future<LocalImportResult> pickAudioAndLyricsFiles() async {
    final picked = await FilePicker.pickFiles(
      dialogTitle: 'Chọn file nhạc (FLAC / MP3 / WAV...) hoặc lời .lrc',
      type: FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    if (picked.isEmpty) {
      return const LocalImportResult(songs: [], lyricsByBaseName: {});
    }

    final lyricsMap = <String, String>{};
    final audioFiles = <PlatformFile>[];

    for (final file in picked) {
      final ext = (file.extension ?? '').toLowerCase();
      if (ext == 'lrc') {
        try {
          final bytes = await _readLeadingStreamBytes(
            file,
            maxBytes: 512 * 1024,
          );
          final content = utf8.decode(bytes, allowMalformed: true).trim();
          if (content.isNotEmpty) {
            lyricsMap[_normalizedBaseName(file.name)] = content;
          }
        } catch (_) {
          // Bỏ qua file .lrc lỗi định dạng
        }
      } else if (audioExtensions.contains(ext)) {
        audioFiles.add(file);
      }
    }

    // Xử lý song song theo lô 4 file để nạp nhanh hàng chục file FLAC Hi-Res mà không tăng đột biến RAM
    const batchSize = 4;
    final songs = <Song>[];
    for (int i = 0; i < audioFiles.length; i += batchSize) {
      final end = (i + batchSize < audioFiles.length)
          ? i + batchSize
          : audioFiles.length;
      final batch = audioFiles.sublist(i, end);
      final converted = await Future.wait(
        batch.map((pf) => _convertPlatformFileToSong(pf, lyricsMap)),
      );
      songs.addAll(converted);
    }

    return LocalImportResult(songs: songs, lyricsByBaseName: lyricsMap);
  }

  Future<Song> _convertPlatformFileToSong(
    PlatformFile pf,
    Map<String, String> pickedLyrics,
  ) async {
    final ext = (pf.extension ?? 'audio').toLowerCase();
    final baseName = _stripExtension(pf.name);
    final normalizedKey = _normalizedBaseName(pf.name);
    final fileSize = pf.lengthSync() ?? await pf.length();
    final diskPath = kIsWeb ? null : pf.path;

    String? title;
    String? artist;
    String? album;
    Duration? duration;
    int? sampleRate;
    int? bitDepth;
    int? channels;
    int? bitrateKbps;
    Uint8List? coverBytes;
    String? rawLyrics = pickedLyrics[normalizedKey];

    // 1. Trên Android/macOS nếu có đường dẫn file cục bộ, đọc đầy đủ tag qua audio_metadata_reader
    if (diskPath != null) {
      final meta = await readAudioFileMetadata(diskPath);
      title = meta?.title;
      artist = meta?.artist;
      album = meta?.album;
      duration = meta?.duration;
      sampleRate = meta?.sampleRate;
      bitDepth = meta?.bitDepth;
      channels = meta?.channels;
      bitrateKbps = meta?.bitrateKbps;
      coverBytes = meta?.coverBytes;
      rawLyrics ??= meta?.lyrics ?? await readSiblingLrcFile(diskPath);
    }

    // 2. Với file FLAC trên Web (hoặc Android content:// URI), đọc header nhị phân trực tiếp từ đầu stream
    if (ext == 'flac' && (sampleRate == null || bitDepth == null || title == null)) {
      try {
        // Dừng đọc ngay khi gặp cờ kết thúc metadata FLAC (`isLastBlock`),
        // tối đa 6 MB để mở siêu nhanh & nhẹ RAM kể cả với kho 40+ file FLAC 24/192
        final headerBytes = await _readLeadingStreamBytes(
          pf,
          maxBytes: 6 * 1024 * 1024,
          stopAtFlacMetadataEnd: true,
        );
        final flac = FlacHeaderParser.parse(headerBytes, includePicture: true);
        if (flac != null) {
          title ??= flac.title;
          artist ??= flac.artist;
          album ??= flac.album;
          duration ??= flac.duration;
          sampleRate ??= flac.sampleRate;
          bitDepth ??= flac.bitDepth;
          channels ??= flac.channels;
          coverBytes ??= flac.coverBytes;
          rawLyrics ??= flac.lyrics;
        }
      } catch (_) {
        // Vẫn cho phát nhạc bình thường nếu không đọc được tag nhúng
      }
    }

    final parsedFromName = _guessTitleArtistFromFilename(baseName);
    final uriString = pf.uri.toString();

    return Song(
      id: 'import:${pf.name.hashCode.toUnsigned(32)}:${fileSize ?? uriString.hashCode.toUnsigned(32)}',
      title: title ?? parsedFromName.$1,
      artist: artist ?? parsedFromName.$2,
      album: album ?? (kIsWeb ? 'Nhập từ máy Mac' : 'Nhập từ thiết bị'),
      format: ext.toUpperCase(),
      sourceType: kIsWeb ? SongSourceType.webBlob : SongSourceType.deviceFile,
      sourceUri: uriString,
      duration: duration ?? Duration.zero,
      bitDepth: bitDepth,
      sampleRate: sampleRate,
      channels: channels,
      fileSizeBytes: fileSize,
      bitrateKbps: bitrateKbps,
      coverBytes: coverBytes,
      rawLyrics: rawLyrics,
      filePath: diskPath ?? pf.name,
    );
  }

  /// Đọc tối đa [maxBytes] byte đầu tiên từ stream để trích metadata an toàn cho file Hi-Res lớn.
  /// Khi [stopAtFlacMetadataEnd] là `true`, sẽ ngắt stream ngay khi đọc đủ khối metadata cuối cùng của FLAC.
  Future<Uint8List> _readLeadingStreamBytes(
    PlatformFile pf, {
    required int maxBytes,
    bool stopAtFlacMetadataEnd = false,
  }) async {
    final builder = BytesBuilder(copy: false);
    int collected = 0;
    try {
      await for (final chunk in pf.readAsByteStream()) {
        final remaining = maxBytes - collected;
        if (remaining <= 0) break;
        if (chunk.length <= remaining) {
          builder.add(chunk);
          collected += chunk.length;
        } else {
          builder.add(Uint8List.sublistView(chunk, 0, remaining));
          collected += remaining;
          break;
        }

        if (stopAtFlacMetadataEnd && collected >= 42) {
          final snapshot = builder.toBytes();
          if (!FlacHeaderParser.isFlacBytes(snapshot)) {
            return snapshot;
          }
          final metadataEnd = FlacHeaderParser.findMetadataEndOffset(snapshot);
          if (metadataEnd != null) {
            return Uint8List.sublistView(snapshot, 0, metadataEnd);
          }
          // Giữ lại dữ liệu đã gom tránh tốn thêm bản sao
          builder.clear();
          builder.add(snapshot);
        }
      }
    } catch (_) {
      if (collected == 0) {
        final full = await pf.readAsBytes();
        return full.length <= maxBytes
            ? full
            : Uint8List.sublistView(full, 0, maxBytes);
      }
    }
    return builder.takeBytes();
  }

  static String _stripExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }

  static String _normalizedBaseName(String fileName) {
    return _stripExtension(fileName).trim().toLowerCase();
  }

  /// Tách tên nghệ sĩ - tên bài hát nếu tên file theo dạng `Artist - Title`.
  static (String, String) _guessTitleArtistFromFilename(String baseName) {
    final clean = baseName.replaceFirst(RegExp(r'^\d{1,3}[\s._-]+'), '').trim();
    final parts = clean.split(' - ');
    if (parts.length >= 2) {
      final artist = parts.first.trim();
      final title = parts.sublist(1).join(' - ').trim();
      if (artist.isNotEmpty && title.isNotEmpty) {
        return (title, artist);
      }
    }
    return (clean.isEmpty ? baseName : clean, 'Nghệ sĩ chưa rõ');
  }
}
