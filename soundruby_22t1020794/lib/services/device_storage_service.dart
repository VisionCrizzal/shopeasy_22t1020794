import '../models/song.dart';

/// Trạng thái quyền truy cập bộ nhớ âm thanh trên thiết bị.
enum StoragePermissionState {
  /// Nền tảng Web hoặc không yêu cầu xin quyền bộ nhớ Android.
  notApplicable,
  unknown,
  granted,
  denied,
  permanentlyDenied,
}

/// Giao diện dịch vụ xin quyền và quét nhạc cục bộ trên điện thoại.
abstract class DeviceStorageService {
  Future<StoragePermissionState> checkPermission();
  Future<StoragePermissionState> requestPermission();
  Future<bool> openSystemSettings();
  Future<List<Song>> scanDeviceAudio();
  Future<List<Song>> loadSongsByPaths(List<String> paths);
}
