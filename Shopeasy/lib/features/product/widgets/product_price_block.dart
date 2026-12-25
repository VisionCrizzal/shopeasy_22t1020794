import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../models/product.dart';

/// Hiển thị giá hiện tại màu cam in đậm và giá gốc màu xám gạch ngang (GD 5 & GD 7).
class ProductPriceBlock extends StatelessWidget {
  final Product product;
  final double priceFontSize;
  final double originalFontSize;

  const ProductPriceBlock({
    super.key,
    required this.product,
    this.priceFontSize = 14,
    this.originalFontSize = 11.5,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.paddingS,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          product.formattedPrice,
          style: TextStyle(
            color: AppColors.secondary,
            fontSize: priceFontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
        if (product.hasDiscount)
          Text(
            product.formattedOriginalPrice,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: originalFontSize,
              decoration: TextDecoration.lineThrough,
              decorationColor: AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}
