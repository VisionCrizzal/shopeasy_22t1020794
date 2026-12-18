import 'package:flutter/material.dart';
import '../../../core/utils/currency_formatter.dart';

/// Mô tả một khung hình minh họa trong bộ sưu tập ảnh sản phẩm (PageView GD 7).
class ProductVisualSlide {
  final String label;
  final IconData icon;
  final Color tint;
  final String? imagePath;
  final BoxFit imageFit;

  const ProductVisualSlide({
    required this.label,
    required this.icon,
    required this.tint,
    this.imagePath,
    this.imageFit = BoxFit.contain,
  });
}

/// Model sản phẩm chuẩn dùng cho GD 5 (ProductCard), GD 6, GD 7 và GD 8.
class Product {
  final String id;
  final String name;
  final String category;
  final int price;
  final int? originalPrice;
  final double rating;
  final int reviewCount;
  final String description;
  final IconData icon;
  final Color accentColor;
  final List<ProductVisualSlide> slides;
  final bool inStock;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.originalPrice,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.slides,
    this.inStock = true,
  });

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  String get formattedPrice => CurrencyFormatter.formatVnd(price);

  String get formattedOriginalPrice =>
      originalPrice != null ? CurrencyFormatter.formatVnd(originalPrice!) : '';

  String get formattedReviewCount => CurrencyFormatter.formatCount(reviewCount);
}
