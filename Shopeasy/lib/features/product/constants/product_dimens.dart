/// Hằng số kích thước và ngưỡng nghiệp vụ riêng cho module Sản phẩm & Giỏ hàng.
class ProductDimens {
  ProductDimens._();

  // Kích thước cho ProductCard (GD 5) & Lưới (GD 6)
  static const double cardImageHeight = 124.0;
  static const double cardBaseExtent = 316.0;
  static const double cardDemoWidth = 180.0;
  static const double titleBlockHeight = 40.0;
  static const double searchBarRadius = 24.0;
  static const double categoryChipsHeight = 48.0;
  static const double starIconSize = 13.0;
  static const double badgeRadius = 6.0;
  static const double favoriteButtonSize = 36.0;
  static const double gridSpacing = 12.0;

  // Responsive breakpoints (theo flutter-build-responsive-layout)
  static const double tabletBreakpoint = 600.0;
  static const double desktopBreakpoint = 900.0;

  // Kích thước cho Chi tiết sản phẩm (GD 7)
  static const double detailExpandedHeight = 300.0;
  static const double dotSize = 8.0;
  static const double activeDotWidth = 22.0;

  // Nghiệp vụ & kích thước cho Giỏ hàng (GD 8)
  static const int freeShippingThreshold = 500000;
  static const int defaultShippingFee = 30000;
  static const double qtyButtonSize = 36.0;
  static const int defaultDescMaxLines = 3;
}
