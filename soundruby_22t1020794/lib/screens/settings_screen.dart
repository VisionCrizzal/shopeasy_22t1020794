import 'package:flutter/material.dart';

import '../controllers/library_store.dart';
import '../core/theme/soundruby_theme.dart';
import '../core/utils/soundruby_snackbar.dart';
import '../services/device_storage_service.dart';

/// Màn hình Cài đặt (`Settings`):
/// quản lý quyền bộ nhớ & quét nhạc, đổi Sáng/Tối, phím tắt bàn phím,
/// xóa dữ liệu cục bộ (có AlertDialog xác nhận) và thông tin sinh viên.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.libraryStore,
    required this.onAddFiles,
  });

  final LibraryStore libraryStore;
  final VoidCallback onAddFiles;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = libraryStore.themeMode == ThemeMode.dark;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
          children: [
            _SectionLabel(label: 'BỘ NHỚ & THƯ VIỆN NHẠC'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.folder_open_rounded),
                    title: const Text('Thêm file nhạc từ máy (FLAC / MP3 / .lrc)'),
                    subtitle: const Text(
                      'Mở trực tiếp file nhạc Hi-Res từ Mac (Chrome) hoặc Android',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: onAddFiles,
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.sd_storage_rounded),
                    title: const Text('Quyền truy cập bộ nhớ thiết bị'),
                    subtitle: Text(_permissionLabel(libraryStore.permissionState)),
                    trailing: TextButton(
                      onPressed: libraryStore.isScanning
                          ? null
                          : () => _handleStorageAction(context),
                      child: Text(_permissionActionLabel(libraryStore.permissionState)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _SectionLabel(label: 'GIAO DIỆN & PHÁT NHẠC'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: Icon(
                      isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    ),
                    title: const Text('Giao diện tối (Dark Mode)'),
                    subtitle: const Text(
                      'Mặc định dùng giao diện sáng; bật để chuyển nền tối kèm ánh sáng động',
                    ),
                    value: isDark,
                    onChanged: libraryStore.setDarkMode,
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(Icons.keyboard_rounded),
                    title: Text('Phím tắt trên Chrome / Mac'),
                    subtitle: Text(
                      'Space: Phát/Tạm dừng • ←/→: Tua 5s • Shift + ←/→: Đổi bài',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _SectionLabel(label: 'DỮ LIỆU CỤC BỘ'),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.delete_sweep_rounded,
                  color: theme.colorScheme.error,
                ),
                title: Text(
                  'Đặt lại Playlist & Yêu thích',
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Xóa danh sách yêu thích, lịch sử nghe gần đây và các playlist đã lưu',
                ),
                onTap: () => _confirmReset(context),
              ),
            ),

            const SizedBox(height: 20),
            _SectionLabel(label: 'THÔNG TIN ỨNG DỤNG'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          colors: [
                            SoundRubyColors.rubyGlow,
                            SoundRubyColors.rubyPrimary,
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.diamond_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SoundRUBY • v1.0.0',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Đồ án cuối kỳ Flutter — Ứng dụng nghe nhạc Offline Hi-Res FLAC',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.72),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sinh viên: Nguyễn Ngọc Vĩ • MSSV: 22T1020794 • Lớp: K46D',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: SoundRubyColors.rubyGlow,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _permissionLabel(StoragePermissionState state) => switch (state) {
    StoragePermissionState.notApplicable =>
      'Đang chạy trên Web/Desktop — dùng "Thêm file nhạc từ máy" để chọn nhạc FLAC',
    StoragePermissionState.granted =>
      'Đã cấp quyền • Sẵn sàng quét thư mục Music & Download',
    StoragePermissionState.denied =>
      'Chưa cấp quyền đọc bộ nhớ âm thanh (READ_MEDIA_AUDIO)',
    StoragePermissionState.permanentlyDenied =>
      'Quyền bị từ chối vĩnh viễn — hãy bật trong Cài đặt ứng dụng',
    StoragePermissionState.unknown => 'Đang kiểm tra quyền bộ nhớ...',
  };

  String _permissionActionLabel(StoragePermissionState state) => switch (state) {
    StoragePermissionState.notApplicable => 'Chọn file',
    StoragePermissionState.granted => 'Quét lại',
    StoragePermissionState.permanentlyDenied => 'Mở Cài đặt',
    StoragePermissionState.denied ||
    StoragePermissionState.unknown => 'Cấp quyền',
  };

  Future<void> _handleStorageAction(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    switch (libraryStore.permissionState) {
      case StoragePermissionState.notApplicable:
        onAddFiles();
      case StoragePermissionState.granted:
        final added = await libraryStore.scanDeviceLibrary();
        showSoundRubySnackBar(
          messenger,
          message: added > 0
              ? 'Đã quét thêm $added bài hát mới'
              : 'Thư viện thiết bị đã được cập nhật mới nhất',
        );
      case StoragePermissionState.permanentlyDenied:
        await libraryStore.openDeviceAppSettings();
      case StoragePermissionState.denied:
      case StoragePermissionState.unknown:
        await libraryStore.requestStoragePermissionAndScan();
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đặt lại dữ liệu?'),
        content: const Text(
          'Hành động này sẽ xóa toàn bộ Playlist, bài Yêu thích và lịch sử nghe gần đây đã lưu trong ứng dụng.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Xác nhận xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await libraryStore.resetUserData();
      showSoundRubySnackBar(
        messenger,
        message: 'Đã đặt lại dữ liệu cục bộ của SoundRUBY',
      );
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          letterSpacing: 1.1,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
