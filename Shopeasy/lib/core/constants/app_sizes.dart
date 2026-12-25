// lib/core/constants/app_sizes.dart
class AppSizes {
  // Padding và margin tiêu chuẩn (Slide 61)
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;

  // Bo góc (Slide 61)
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 16.0;

  // Kích thước icon (Slide 61)
  static const double iconS = 16.0;
  static const double iconM = 24.0;

  // Kích thước hình ảnh tiêu chuẩn
  static const double thumbnailSize = 80.0;
  static const double productImageHeight = 220.0;

  // Giới hạn chiều rộng khung nội dung trên màn hình rộng (Web / Tablet)
  static const double maxCompactWidth = 720.0;
  static const double maxContentWidth = 1120.0;

  // Alias tương thích ngược
  static const double paddingSmall = paddingS;
  static const double paddingMedium = paddingM;
  static const double paddingLarge = paddingL;
  static const double radiusSmall = radiusS;
  static const double radiusMedium = radiusM;
  static const double radiusLarge = radiusL;

  AppSizes._(); // Constructor private, ngăn tạo instance
}
