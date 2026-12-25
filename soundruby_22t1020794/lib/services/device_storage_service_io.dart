import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

import '../models/song.dart';
import 'device_storage_service.dart';
import 'metadata_helper_io.dart';

/// Dịch vụ xin quyền bộ nhớ (`READ_MEDIA_AUDIO` / `READ_EXTERNAL_STORAGE`) và quét
/// tự động nhạc FLAC/MP3/WAV/M4A/OGG trên Android (cùng hỗ trợ an toàn trên desktop IO).
class PlatformDeviceStorageService implements DeviceStorageService {
  static const Set<String> supportedAudioExtensions = {
    'flac',
    'mp3',
    'wav',
    'm4a',
    'aac',
    'ogg',
  };

  @override
  Future<StoragePermissionState> checkPermission() async {
    if (!Platform.isAndroid) {
      return StoragePermissionState.notApplicable;
    }
    try {
      final audioStatus = await Permission.audio.status;
      if (audioStatus.isGranted) return StoragePermissionState.granted;

      final storageStatus = await Permission.storage.status;
      if (storageStatus.isGranted) return StoragePermissionState.granted;

      if (audioStatus.isPermanentlyDenied ||
          storageStatus.isPermanentlyDenied) {
        return StoragePermissionState.permanentlyDenied;
      }
      return StoragePermissionState.denied;
    } catch (_) {
      return StoragePermissionState.denied;
    }
  }

  @override
  Future<StoragePermissionState> requestPermission() async {
    if (!Platform.isAndroid) {
      return StoragePermissionState.notApplicable;
    }
    try {
      // Xin quyền đọc âm thanh (Android 13+) trước; fallback READ_EXTERNAL_STORAGE cho Android <= 12
      final audioResult = await Permission.audio.request();
      PermissionStatus effective = audioResult;

      if (!audioResult.isGranted) {
        final storageResult = await Permission.storage.request();
        if (storageResult.isGranted) {
          effective = storageResult;
        } else if (storageResult.isPermanentlyDenied) {
          effective = storageResult;
        }
      }

      // Xin thêm quyền thông báo (Android 13+) để Media Notification hiển thị ngay trên thanh trạng thái
      if (effective.isGranted) {
        try {
          await Permission.notification.request();
        } catch (_) {
          // Không chặn phát nhạc nếu người dùng bỏ qua quyền thông báo
        }
        return StoragePermissionState.granted;
      }
      if (effective.isPermanentlyDenied) {
        return StoragePermissionState.permanentlyDenied;
      }
      return StoragePermissionState.denied;
    } catch (_) {
      return StoragePermissionState.denied;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    if (!Platform.isAndroid && !Platform.isIOS) return false;
    return openAppSettings();
  }

  @override
  Future<List<Song>> scanDeviceAudio() async {
    if (!Platform.isAndroid) return const [];

    const candidateDirs = [
      '/storage/emulated/0/Music',
      '/storage/emulated/0/Download',
      '/storage/emulated/0/Downloads',
      '/storage/emulated/0/Audio',
    ];

    final discovered = <Song>[];
    final seenPaths = <String>{};

    for (final dirPath in candidateDirs) {
      final dir = Directory(dirPath);
      if (!await dir.exists()) continue;

      try {
        await for (final entity in dir.list(
          recursive: true,
          followLinks: false,
        )) {
          if (entity is! File) continue;
          final path = entity.path;
          if (seenPaths.contains(path)) continue;

          final ext = _extensionOf(path);
          if (!supportedAudioExtensions.contains(ext)) continue;
          seenPaths.add(path);

          final song = await _buildSongFromFile(entity, ext);
          discovered.add(song);
        }
      } catch (_) {
        // Bỏ qua thư mục hệ thống bị hạn chế truy cập
      }
    }

    return discovered;
  }

  /// Khôi phục danh sách bài hát từ các đường dẫn file cục bộ đã từng chọn qua `Add files`
  /// (không copy file vào cache, giữ nguyên ID khớp với Playlist & Yêu thích đã lưu).
  @override
  Future<List<Song>> loadSongsByPaths(List<String> paths) async {
    if (paths.isEmpty) return const [];

    final restored = <Song>[];
    final seenPaths = <String>{};

    for (final rawPath in paths) {
      if (rawPath.isEmpty || !seenPaths.add(rawPath)) continue;
      final ext = _extensionOf(rawPath);
      if (!supportedAudioExtensions.contains(ext)) continue;

      final file = File(rawPath);
      if (!await file.exists()) continue;

      try {
        final song = await _buildSongFromFile(
          file,
          ext,
          useImportId: true,
        );
        restored.add(song);
      } catch (_) {
        // Bỏ qua file bị xóa hoặc không còn quyền đọc
      }
    }

    return restored;
  }

  Future<Song> _buildSongFromFile(
    File file,
    String ext, {
    bool useImportId = false,
  }) async {
    final path = file.path;
    final fileName = path.split(Platform.pathSeparator).last;
    final baseName = _stripExtension(fileName);
    final size = await file.length();

    final metadata = await readAudioFileMetadata(path);
    final siblingLrc =
        metadata?.lyrics ?? await readSiblingLrcFile(path);
    final songId = useImportId
        ? 'import:${fileName.hashCode.toUnsigned(32)}:$size'
        : 'device:${path.hashCode.toUnsigned(32)}:$size';

    return Song(
      id: songId,
      title: metadata?.title ?? baseName,
      artist: metadata?.artist ?? 'Nghệ sĩ chưa rõ',
      album: metadata?.album ?? _parentFolderName(path),
      format: ext.toUpperCase(),
      sourceType: SongSourceType.deviceFile,
      sourceUri: Uri.file(path).toString(),
      duration: metadata?.duration ?? Duration.zero,
      bitDepth: metadata?.bitDepth,
      sampleRate: metadata?.sampleRate,
      channels: metadata?.channels,
      fileSizeBytes: size,
      bitrateKbps: metadata?.bitrateKbps,
      coverBytes: metadata?.coverBytes,
      rawLyrics: siblingLrc,
      filePath: path,
    );
  }

  static String _extensionOf(String path) {
    final dot = path.lastIndexOf('.');
    if (dot < 0 || dot == path.length - 1) return '';
    return path.substring(dot + 1).toLowerCase();
  }

  static String _stripExtension(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return dot > 0 ? fileName.substring(0, dot) : fileName;
  }

  static String _parentFolderName(String path) {
    final parts = path.split(Platform.pathSeparator);
    if (parts.length >= 2) {
      final parent = parts[parts.length - 2].trim();
      if (parent.isNotEmpty) return parent;
    }
    return 'Thư mục thiết bị';
  }
}

DeviceStorageService createDeviceStorageService() =>
    PlatformDeviceStorageService();
