import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../models/product.dart';

/// Khung minh họa sản phẩm hoạt động 100% offline theo bảng màu & icon đặc trưng.
class ProductVisual extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final double iconSize;
  final String? slideLabel;
  final String? heroTag;

  const ProductVisual({
    super.key,
    required this.icon,
    required this.accentColor,
    this.iconSize = 52,
    this.slideLabel,
    this.heroTag,
  });

  factory ProductVisual.fromProduct(
    Product product, {
    double iconSize = 52,
    int slideIndex = 0,
    bool showSlideLabel = false,
    String? heroTag,
  }) {
    final ProductVisualSlide slide = slideIndex < product.slides.length
        ? product.slides[slideIndex]
        : ProductVisualSlide(
            label: product.category,
            icon: product.icon,
            tint: product.accentColor,
          );

    return ProductVisual(
      icon: slide.icon,
      accentColor: slide.tint,
      iconSize: iconSize,
      slideLabel: showSlideLabel ? slide.label : null,
      heroTag: heroTag,
    );
  }

  Widget _buildArtwork() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.14),
            AppColors.primaryLight.withValues(alpha: 0.45),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: iconSize * 0.72,
              backgroundColor: Colors.white.withValues(alpha: 0.85),
              child: Icon(icon, size: iconSize, color: accentColor),
            ),
            if (slideLabel != null) ...[
              const SizedBox(height: AppSizes.paddingS),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: AppSizes.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(AppSizes.radiusL),
                ),
                child: Text(
                  slideLabel!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget artwork = _buildArtwork();
    if (heroTag == null) return artwork;
    return Hero(tag: heroTag!, child: artwork);
  }
}
