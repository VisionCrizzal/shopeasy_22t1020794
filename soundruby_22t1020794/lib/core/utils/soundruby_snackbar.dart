import 'package:flutter/material.dart';

import '../theme/soundruby_theme.dart';

/// Hiển thị thông báo nổi (`SnackBar`) thống nhất cho **SoundRUBY**:
/// - Luôn tự động ẩn sau thời gian nhất định (`persist: false`), kể cả khi có nút hành động (`Phát ngay`, `Hoàn tác`).
/// - Khi `MiniPlayerBar` đang hiển thị, vị trí tự động được đẩy lên cao hơn thông qua
///   `SnackBarThemeData.insetPadding` trong `AppShell` để không che khuất thanh trình phát.
void showSoundRubySnackBar(
  ScaffoldMessengerState messenger, {
  required String message,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final hasAction = actionLabel != null && onAction != null;
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: duration ?? Duration(seconds: hasAction ? 4 : 3),
        action: hasAction
            ? SnackBarAction(
                label: actionLabel,
                textColor: SoundRubyColors.rubyGlow,
                onPressed: onAction,
              )
            : null,
      ),
    );
}
