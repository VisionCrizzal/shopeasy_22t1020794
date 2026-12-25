import '../models/song.dart';
import 'device_storage_service.dart';

/// Phiên bản trên Web: trình duyệt dùng nút `Add files` nên bỏ qua luồng quyền bộ nhớ Android.
class PlatformDeviceStorageService implements DeviceStorageService {
  @override
  Future<StoragePermissionState> checkPermission() async {
    return StoragePermissionState.notApplicable;
  }

  @override
  Future<StoragePermissionState> requestPermission() async {
    return StoragePermissionState.notApplicable;
  }

  @override
  Future<bool> openSystemSettings() async => false;

  @override
  Future<List<Song>> scanDeviceAudio() async => const [];

  @override
  Future<List<Song>> loadSongsByPaths(List<String> paths) async => const [];
}

DeviceStorageService createDeviceStorageService() =>
    PlatformDeviceStorageService();
