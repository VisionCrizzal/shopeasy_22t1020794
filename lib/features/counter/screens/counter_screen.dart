import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/responsive_center.dart';

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int _counter = 0;

  // Bảng màu AppColors dùng để animate màu chữ khi số đếm thay đổi
  static const List<Color> _activeColors = [
    AppColors.primary,
    AppColors.success,
    AppColors.secondary,
    AppColors.error,
  ];

  Color get _counterColor {
    if (_counter == 0) {
      return AppColors.textSecondary;
    }
    return _activeColors[(_counter - 1) % _activeColors.length];
  }

  String get _colorLabel {
    if (_counter == 0) return 'Mặc định (AppColors.textSecondary)';
    switch ((_counter - 1) % _activeColors.length) {
      case 0:
        return 'Xanh chủ đạo (AppColors.primary)';
      case 1:
        return 'Xanh lá (AppColors.success)';
      case 2:
        return 'Cam nổi bật (AppColors.secondary)';
      default:
        return 'Đỏ cảnh báo (AppColors.error)';
    }
  }

  void _increment() {
    setState(() {
      _counter++;
    });
  }

  void _decrement() {
    if (_counter <= 0) return;
    setState(() {
      _counter--;
    });
  }

  void _reset() {
    if (_counter == 0) return;
    setState(() {
      _counter = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Color activeColor = _counterColor;

    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('BTVN Chương 3 - Bài 2: Counter App'),
          actions: [
            IconButton(
              onPressed: _counter > 0 ? _reset : null,
              tooltip: 'Reset về 0',
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: SafeArea(
          child: ResponsiveCenter(
            maxWidth: AppSizes.maxCompactWidth,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Thẻ hiển thị số đếm trung tâm
                Card(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSizes.paddingL + AppSizes.paddingS,
                      horizontal: AppSizes.paddingL,
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Giá trị bộ đếm hiện tại',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: AppSizes.paddingM),

                        // Animate màu chữ mượt mà mỗi khi số đếm thay đổi
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          style: TextStyle(
                            fontSize: 76,
                            fontWeight: FontWeight.bold,
                            color: activeColor,
                            height: 1.1,
                          ),
                          child: Text('$_counter'),
                        ),

                        const SizedBox(height: AppSizes.paddingM),

                        // Nhãn hiển thị trạng thái màu đang áp dụng
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.paddingM,
                            vertical: AppSizes.paddingXS + 2,
                          ),
                          decoration: BoxDecoration(
                            color: activeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusL,
                            ),
                          ),
                          child: Text(
                            _colorLabel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: activeColor,
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSizes.paddingS),
                        Text(
                          _counter == 0
                              ? 'Đã chạm giới hạn không âm (tối thiểu là 0)'
                              : 'Nhấn Tăng / Giảm để đổi số và chuyển màu chữ',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSizes.paddingL + AppSizes.paddingS),

                // Cụm 3 nút điều khiển: Giảm (không âm), Reset, Tăng
                Row(
                  children: [
                    // Nút Giảm (giới hạn >= 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _counter > 0 ? _decrement : null,
                        icon: const Icon(Icons.remove_rounded),
                        label: const Text('Giảm'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          foregroundColor: AppColors.error,
                          side: BorderSide(
                            color: _counter > 0
                                ? AppColors.error
                                : AppColors.divider,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusM,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingS),

                    // Nút Reset về 0
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _counter > 0 ? _reset : null,
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('Reset'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          foregroundColor: AppColors.textPrimary,
                          side: BorderSide(
                            color: _counter > 0
                                ? AppColors.textSecondary
                                : AppColors.divider,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.radiusM,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.paddingS),

                    // Nút Tăng
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _increment,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Tăng'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }
}
