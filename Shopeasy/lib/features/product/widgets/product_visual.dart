import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../models/product.dart';

/// Khung minh họa sản phẩm hỗ trợ ảnh asset thật hoặc fallback vector offline.
class ProductVisual extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final double iconSize;
  final String? slideLabel;
  final String? heroTag;
  final String? imagePath;
  final BoxFit imageFit;

  const ProductVisual({
    super.key,
    required this.icon,
    required this.accentColor,
    this.iconSize = 52,
    this.slideLabel,
    this.heroTag,
    this.imagePath,
    this.imageFit = BoxFit.contain,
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
      imagePath: slide.imagePath,
      imageFit: slide.imageFit,
    );
  }

  Widget _buildSlideBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: AppSizes.paddingXS,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildPhotoArtwork(String path) {
    return ColoredBox(
      color: Colors.white,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            path,
            fit: imageFit,
            errorBuilder: (_, _, _) => _buildFallbackArtwork(),
          ),
          if (slideLabel != null)
            Positioned(
              bottom: 34,
              left: 0,
              right: 0,
              child: Center(child: _buildSlideBadge(slideLabel!)),
            ),
        ],
      ),
    );
  }

  Widget _buildFallbackArtwork() {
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
              _buildSlideBadge(slideLabel!),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget artwork = imagePath != null
        ? _buildPhotoArtwork(imagePath!)
        : _buildFallbackArtwork();
    if (heroTag == null) return artwork;
    return Hero(tag: heroTag!, child: artwork);
  }
}
