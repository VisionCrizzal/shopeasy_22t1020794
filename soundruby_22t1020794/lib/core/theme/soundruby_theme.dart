import 'package:flutter/material.dart';

/// Bảng màu và cấu hình giao diện cho **SoundRUBY** (lấy cảm hứng từ BitSpring:
/// nền tối ấm dạng audiophile glass pill kết hợp điểm nhấn đỏ Ruby).
class SoundRubyColors {
  SoundRubyColors._();

  // Điểm nhấn Ruby
  static const Color rubyPrimary = Color(0xFFE11D48);
  static const Color rubyGlow = Color(0xFFFB7185);
  static const Color rubySoft = Color(0xFF9F1239);
  static const Color hiResGold = Color(0xFFF59E0B);

  // Dark audiophile surfaces (tông tối ấm như ảnh tham khảo BitSpring)
  static const Color darkBackground = Color(0xFF120C0E);
  static const Color darkSurface = Color(0xFF1B1215);
  static const Color darkSurfaceElevated = Color(0xFF251A1E);
  static const Color darkBorder = Color(0xFF3A292F);
  static const Color darkTextPrimary = Color(0xFFF9F3F5);
  static const Color darkTextSecondary = Color(0xFFB5A1A8);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF8F4F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF1E7EA);
  static const Color lightBorder = Color(0xFFE3D3D8);
  static const Color lightTextPrimary = Color(0xFF1F1418);
  static const Color lightTextSecondary = Color(0xFF6B565E);
}

class SoundRubyTheme {
  SoundRubyTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      primary: SoundRubyColors.rubyPrimary,
      onPrimary: Colors.white,
      secondary: SoundRubyColors.rubyGlow,
      onSecondary: Color(0xFF22070E),
      surface: SoundRubyColors.darkSurface,
      onSurface: SoundRubyColors.darkTextPrimary,
      surfaceContainerHighest: SoundRubyColors.darkSurfaceElevated,
      outline: SoundRubyColors.darkBorder,
      error: Color(0xFFF87171),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SoundRubyColors.darkBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: SoundRubyColors.darkTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: SoundRubyColors.darkSurface.withValues(alpha: 0.82),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SoundRubyColors.darkBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SoundRubyColors.darkBorder,
        thickness: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: SoundRubyColors.rubyGlow,
        inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
        thumbColor: Colors.white,
        overlayColor: SoundRubyColors.rubyPrimary.withValues(alpha: 0.25),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        backgroundColor: SoundRubyColors.darkSurfaceElevated,
        contentTextStyle: const TextStyle(color: SoundRubyColors.darkTextPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: SoundRubyColors.darkBorder),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SoundRubyColors.darkSurface,
        indicatorColor: SoundRubyColors.rubyPrimary.withValues(alpha: 0.22),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? SoundRubyColors.rubyGlow
                : SoundRubyColors.darkTextSecondary,
          );
        }),
      ),
    );
  }

  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: SoundRubyColors.rubyPrimary,
      onPrimary: Colors.white,
      secondary: SoundRubyColors.rubySoft,
      onSecondary: Colors.white,
      surface: SoundRubyColors.lightSurface,
      onSurface: SoundRubyColors.lightTextPrimary,
      surfaceContainerHighest: SoundRubyColors.lightSurfaceElevated,
      outline: SoundRubyColors.lightBorder,
      error: Color(0xFFDC2626),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: SoundRubyColors.lightBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: SoundRubyColors.lightTextPrimary,
      ),
      cardTheme: CardThemeData(
        color: SoundRubyColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SoundRubyColors.lightBorder),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: SoundRubyColors.lightBorder,
        thickness: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: SoundRubyColors.rubyPrimary,
        inactiveTrackColor: SoundRubyColors.rubyPrimary.withValues(alpha: 0.18),
        thumbColor: SoundRubyColors.rubyPrimary,
        overlayColor: SoundRubyColors.rubyPrimary.withValues(alpha: 0.18),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: SoundRubyColors.lightSurface,
        indicatorColor: SoundRubyColors.rubyPrimary.withValues(alpha: 0.14),
      ),
    );
  }
}
