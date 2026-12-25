import 'package:flutter/material.dart';
import '../constants/app_sizes.dart';

/// Căn giữa và giới hạn chiều rộng tối đa trên màn hình lớn (Tablet / Desktop Web)
/// để giao diện không bị kéo giãn tràn ngang.
class ResponsiveCenter extends StatelessWidget {
  final double maxWidth;
  final Widget child;

  const ResponsiveCenter({
    super.key,
    this.maxWidth = AppSizes.maxContentWidth,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      // Giữ heightFactor: 1.0 để khi dùng trong bottomNavigationBar không chiếm hết chiều cao màn hình.
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
