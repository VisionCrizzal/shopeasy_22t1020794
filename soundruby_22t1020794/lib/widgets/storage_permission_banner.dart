import 'package:flutter/material.dart';

import '../core/theme/soundruby_theme.dart';
import '../services/device_storage_service.dart';

/// Banner xin quyền đọc bộ nhớ âm thanh trên Android (giữ phần còn lại của app vẫn dùng được bình thường).
class StoragePermissionBanner extends StatelessWidget {
  const StoragePermissionBanner({
    super.key,
    required this.permissionState,
    required this.isScanning,
    required this.onRequestPermission,
    required this.onOpenSettings,
  });

  final StoragePermissionState permissionState;
  final bool isScanning;
  final VoidCallback onRequestPermission;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    if (permissionState == StoragePermissionState.notApplicable ||
        permissionState == StoragePermissionState.granted ||
        permissionState == StoragePermissionState.unknown) {
      return const SizedBox.shrink();
    }

    final permanentlyDenied =
        permissionState == StoragePermissionState.permanentlyDenied;
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SoundRubyColors.rubyPrimary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: SoundRubyColors.rubyGlow.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.sd_storage_rounded,
            color: SoundRubyColors.rubyGlow,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permanentlyDenied
                      ? 'Quyền bộ nhớ nhạc đang bị chặn'
                      : 'Cấp quyền đọc kho nhạc trên điện thoại',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  permanentlyDenied
                      ? 'Hãy bật quyền Âm thanh/Bộ nhớ trong Cài đặt hệ thống để SoundRUBY tự quét các file FLAC/MP3.'
                      : 'Cho phép SoundRUBY đọc file FLAC/MP3 trong thư mục Music & Download trên thiết bị.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: isScanning
                ? null
                : (permanentlyDenied ? onOpenSettings : onRequestPermission),
            child: Text(permanentlyDenied ? 'Mở Cài đặt' : 'Cấp quyền'),
          ),
        ],
      ),
    );
  }
}
