import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../constants/product_dimens.dart';
import '../models/product.dart';
import 'product_price_block.dart';
import 'product_rating_row.dart';
import 'product_visual.dart';

/// GD 5 · Thẻ sản phẩm tái sử dụng trên lưới sản phẩm (GD 6) và showcase.
class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;
  final String? heroTagPrefix;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    this.onTap,
    this.onFavoriteToggle,
    this.onAddToCart,
    this.heroTagPrefix,
  });

  @override
  Widget build(BuildContext context) {
    final double textScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.4);

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProductCardImage(
              product: product,
              isFavorite: isFavorite,
              onFavoriteToggle: onFavoriteToggle,
              heroTag:
                  heroTagPrefix != null ? '${heroTagPrefix}_${product.id}' : null,
            ),
            _ProductCardBody(
              product: product,
              textScale: textScale,
              onAddToCart: onAddToCart,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCardImage extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;
  final String? heroTag;

  const _ProductCardImage({
    required this.product,
    required this.isFavorite,
    this.onFavoriteToggle,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusM),
      ),
      child: SizedBox(
        height: ProductDimens.cardImageHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ProductVisual.fromProduct(product, iconSize: 44, heroTag: heroTag),
            if (product.hasDiscount)
              Positioned(
                top: AppSizes.paddingS,
                left: AppSizes.paddingS,
                child: _DiscountBadge(percent: product.discountPercent),
              ),
            Positioned(
              top: AppSizes.paddingXS,
              right: AppSizes.paddingXS,
              child: _FavoriteCircleButton(
                isFavorite: isFavorite,
                onPressed: onFavoriteToggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiscountBadge extends StatelessWidget {
  final int percent;

  const _DiscountBadge({required this.percent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: AppSizes.paddingXS,
      ),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: BorderRadius.circular(ProductDimens.badgeRadius),
      ),
      child: Text(
        '-$percent%',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _FavoriteCircleButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onPressed;

  const _FavoriteCircleButton({
    required this.isFavorite,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              width: ProductDimens.favoriteButtonSize,
              height: ProductDimens.favoriteButtonSize,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isFavorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                size: AppSizes.iconS + 2,
                color: isFavorite ? AppColors.error : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductCardBody extends StatelessWidget {
  final Product product;
  final double textScale;
  final VoidCallback? onAddToCart;

  const _ProductCardBody({
    required this.product,
    required this.textScale,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Cố định khung 2 dòng để mọi thẻ giữ nguyên bố cục dù tên ngắn hay dài
          SizedBox(
            height: ProductDimens.titleBlockHeight * textScale,
            child: Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(height: AppSizes.paddingXS),
          ProductRatingRow(
            rating: product.rating,
            reviewCountText: product.formattedReviewCount,
          ),
          const SizedBox(height: AppSizes.paddingXS),
          SizedBox(
            height: 36 * textScale,
            child: Align(
              alignment: Alignment.centerLeft,
              child: ProductPriceBlock(product: product),
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          FilledButton(
            onPressed: onAddToCart,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size.fromHeight(38),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingS),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusM),
              ),
            ),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Thêm vào giỏ',
                maxLines: 1,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
