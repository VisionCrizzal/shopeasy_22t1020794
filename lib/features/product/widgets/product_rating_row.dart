import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../constants/product_dimens.dart';

/// Hàng hiển thị 5 sao theo điểm đánh giá cùng số lượt đánh giá (GD 5 & GD 7).
class ProductRatingRow extends StatelessWidget {
  final double rating;
  final String reviewCountText;
  final double iconSize;
  final double fontSize;
  final bool showReviewSuffix;

  const ProductRatingRow({
    super.key,
    required this.rating,
    required this.reviewCountText,
    this.iconSize = ProductDimens.starIconSize,
    this.fontSize = 11.5,
    this.showReviewSuffix = false,
  });

  IconData _starIconAt(int index) {
    if (rating >= index + 1) {
      return Icons.star_rounded;
    }
    if (rating >= index + 0.5) {
      return Icons.star_half_rounded;
    }
    return Icons.star_border_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final String countLabel = showReviewSuffix
        ? ' · $reviewCountText đánh giá'
        : ' ($reviewCountText)';

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < 5; i++)
            Icon(_starIconAt(i), size: iconSize, color: Colors.amber),
          const SizedBox(width: 4),
          Text(
            '${rating.toStringAsFixed(1)}$countLabel',
            style: TextStyle(
              fontSize: fontSize,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
