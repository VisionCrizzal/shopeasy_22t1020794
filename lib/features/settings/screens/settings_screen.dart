import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../auth/models/mock_auth_store.dart';
import '../../auth/screens/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  final bool popLoginOnSuccess;

  const SettingsScreen({
    super.key,
    this.popLoginOnSuccess = false,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Nhóm 1 (TÀI KHOẢN): Trạng thái bật/tắt lưu trong State
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;
  bool _rememberLoginEnabled = true;

  // Nhóm 2 (ỨNG DỤNG): Giá trị được chọn từ BottomSheet
  String _selectedLanguage = 'Tiếng Việt';
  String _selectedFontSize = 'Vừa';
  String _selectedAppInfo = 'Phiên bản 1.0.0 (ShopEasy)';

  Future<void> _showOptionBottomSheet({
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    final String? result = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusL),
        ),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSizes.paddingM),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingL,
                    vertical: AppSizes.paddingS,
                  ),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const Divider(color: AppColors.divider, height: 1),
                ...options.map((String option) {
                  final bool isSelected = option == currentValue;
                  return ListTile(
                    title: Text(
                      option,
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(sheetContext).pop(option),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (result != null && mounted) {
      setState(() {
        onSelected(result);
      });
    }
  }

  Future<void> _confirmLogout() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận đăng xuất'),
          content: const Text(
            'Bạn có chắc chắn muốn đăng xuất khỏi tài khoản ShopEasy không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Hủy',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Đăng xuất'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      MockAuthStore.logout();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã đăng xuất thành công'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => LoginScreen(popOnSuccess: widget.popLoginOnSuccess),
        ),
      );
    } else if (confirmed == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã hủy thao tác đăng xuất'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildLeadingCircleIcon(IconData icon) {
    return CircleAvatar(
      radius: 18,
      backgroundColor: AppColors.primaryLight,
      child: Icon(icon, size: 18, color: AppColors.primary),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Cài đặt'),
        ),
        body: ResponsiveCenter(
          maxWidth: AppSizes.maxCompactWidth,
          child: ListView(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          children: [
            // 1. Tiêu đề nhóm 1 chữ in hoa nhỏ màu xám: TÀI KHOẢN
            const Padding(
              padding: EdgeInsets.only(
                left: AppSizes.paddingS,
                bottom: AppSizes.paddingS,
              ),
              child: Text(
                'TÀI KHOẢN',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            // 2. Nhóm đầu dùng SwitchListTile, trạng thái bật tắt lưu trong State
            // 4. Đường kẻ mảnh ngăn cách giữa các mục, không có kẻ ở mục cuối mỗi nhóm
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: _buildLeadingCircleIcon(
                      Icons.notifications_none_rounded,
                    ),
                    title: const Text(
                      'Nhận thông báo',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    value: _notificationsEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    onChanged: (bool value) {
                      setState(() {
                        _notificationsEnabled = value;
                      });
                    },
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  SwitchListTile(
                    secondary: _buildLeadingCircleIcon(
                      Icons.dark_mode_outlined,
                    ),
                    title: const Text(
                      'Chế độ tối',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    value: _darkModeEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    onChanged: (bool value) {
                      setState(() {
                        _darkModeEnabled = value;
                      });
                    },
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  SwitchListTile(
                    secondary: _buildLeadingCircleIcon(
                      Icons.verified_user_outlined,
                    ),
                    title: const Text(
                      'Nhớ đăng nhập',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    value: _rememberLoginEnabled,
                    activeThumbColor: Colors.white,
                    activeTrackColor: AppColors.primary,
                    onChanged: (bool value) {
                      setState(() {
                        _rememberLoginEnabled = value;
                      });
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.paddingL),

            // 1. Tiêu đề nhóm 2 chữ in hoa nhỏ màu xám: ỨNG DỤNG
            const Padding(
              padding: EdgeInsets.only(
                left: AppSizes.paddingS,
                bottom: AppSizes.paddingS,
              ),
              child: Text(
                'ỨNG DỤNG',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: AppColors.textSecondary,
                ),
              ),
            ),

            // 3. Nhóm sau dùng ListTile có mũi tên, chạm vào hiện BottomSheet chọn giá trị
            // 4. Đường kẻ mảnh ngăn cách giữa các mục, không có kẻ ở mục cuối mỗi nhóm
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: _buildLeadingCircleIcon(Icons.language_rounded),
                    title: const Text(
                      'Ngôn ngữ',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      _selectedLanguage,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () {
                      _showOptionBottomSheet(
                        title: 'Chọn ngôn ngữ',
                        options: const [
                          'Tiếng Việt',
                          'English',
                          '日本語 (Japanese)',
                        ],
                        currentValue: _selectedLanguage,
                        onSelected: (String val) => _selectedLanguage = val,
                      );
                    },
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  ListTile(
                    leading: _buildLeadingCircleIcon(Icons.format_size_rounded),
                    title: const Text(
                      'Cỡ chữ',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      _selectedFontSize,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () {
                      _showOptionBottomSheet(
                        title: 'Chọn cỡ chữ hiển thị',
                        options: const ['Nhỏ', 'Vừa', 'Lớn', 'Rất lớn'],
                        currentValue: _selectedFontSize,
                        onSelected: (String val) => _selectedFontSize = val,
                      );
                    },
                  ),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.divider,
                  ),
                  ListTile(
                    leading: _buildLeadingCircleIcon(
                      Icons.info_outline_rounded,
                    ),
                    title: const Text(
                      'Về ứng dụng',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      _selectedAppInfo,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                    onTap: () {
                      _showOptionBottomSheet(
                        title: 'Thông tin về ứng dụng',
                        options: const [
                          'Phiên bản 1.0.0 (ShopEasy)',
                          'Giấy phép mã nguồn mở',
                          'Điều khoản & Chính sách bảo mật',
                        ],
                        currentValue: _selectedAppInfo,
                        onSelected: (String val) => _selectedAppInfo = val,
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.paddingL),

            // 5. Nút Đăng xuất viền đỏ ở cuối, chạm vào hiện hộp thoại xác nhận
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: _confirmLogout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.error, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                  ),
                ),
                child: const Text(
                  'Đăng xuất',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
