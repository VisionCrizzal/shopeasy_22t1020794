import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cart_feedback.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../cart/models/cart_store.dart';
import '../constants/product_dimens.dart';
import '../models/favorite_store.dart';
import '../models/product.dart';
import '../widgets/product_price_block.dart';
import '../widgets/product_rating_row.dart';
import '../widgets/product_visual.dart';

/// GD 7 · Màn hình Chi tiết sản phẩm với SliverAppBar, PageView, mô tả mở rộng và bottom bar cố định.
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final String? heroTag;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.heroTag,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _pageController = PageController();
  int _currentSlide = 0;
  bool _isDescriptionExpanded = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleBuyNow() {
    CartStore.instance.addProduct(widget.product);
    openCartScreen(context);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: ResponsiveCenter(
          child: CustomScrollView(
            slivers: [
              _ProductSliverHeader(
                product: widget.product,
                heroTag: widget.heroTag,
                pageController: _pageController,
                currentSlide: _currentSlide,
                onPageChanged: (int page) => setState(() => _currentSlide = page),
              ),
              SliverToBoxAdapter(
                child: _ProductDetailContent(
                  product: widget.product,
                  isExpanded: _isDescriptionExpanded,
                  onToggleExpand: () => setState(
                    () => _isDescriptionExpanded = !_isDescriptionExpanded,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _DetailBottomBar(
          onAddToCart: () => addToCartWithFeedback(context, widget.product),
          onBuyNow: _handleBuyNow,
        ),
      ),
    );
  }
}

class _ProductSliverHeader extends StatelessWidget {
  final Product product;
  final String? heroTag;
  final PageController pageController;
  final int currentSlide;
  final ValueChanged<int> onPageChanged;

  const _ProductSliverHeader({
    required this.product,
    this.heroTag,
    required this.pageController,
    required this.currentSlide,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: ProductDimens.detailExpandedHeight,
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.surface,
      leadingWidth: 60,
      leading: _FloatingCircleButton(
        tooltip: 'Quay lại',
        icon: Icons.arrow_back_rounded,
        iconColor: AppColors.textPrimary,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      actions: [
        ListenableBuilder(
          listenable: FavoriteStore.instance,
          builder: (BuildContext context, Widget? child) {
            final bool isFav = FavoriteStore.instance.isFavorite(product.id);
            return _FloatingCircleButton(
              tooltip: isFav ? 'Bỏ yêu thích' : 'Thêm yêu thích',
              icon: isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              iconColor: isFav ? AppColors.error : AppColors.textPrimary,
              onPressed: () => FavoriteStore.instance.toggle(product.id),
            );
          },
        ),
        const SizedBox(width: AppSizes.paddingS),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: _ImageGalleryPager(
          product: product,
          heroTag: heroTag,
          pageController: pageController,
          currentSlide: currentSlide,
          onPageChanged: onPageChanged,
        ),
      ),
    );
  }
}

class _FloatingCircleButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onPressed;

  const _FloatingCircleButton({
    required this.tooltip,
    required this.icon,
    required this.iconColor,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.white.withValues(alpha: 0.86),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon, color: iconColor),
        ),
      ),
    );
  }
}

class _ImageGalleryPager extends StatelessWidget {
  final Product product;
  final String? heroTag;
  final PageController pageController;
  final int currentSlide;
  final ValueChanged<int> onPageChanged;

  const _ImageGalleryPager({
    required this.product,
    this.heroTag,
    required this.pageController,
    required this.currentSlide,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: pageController,
          itemCount: product.slides.length,
          onPageChanged: onPageChanged,
          itemBuilder: (BuildContext context, int index) {
            return ProductVisual.fromProduct(
              product,
              iconSize: 72,
              slideIndex: index,
              showSlideLabel: true,
              heroTag: index == 0 ? heroTag : null,
            );
          },
        ),
        Positioned(
          bottom: AppSizes.paddingM,
          left: 0,
          right: 0,
          child: _DotsIndicator(
            count: product.slides.length,
            currentIndex: currentSlide,
          ),
        ),
      ],
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _DotsIndicator({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(count, (int index) {
        final bool isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: isActive ? ProductDimens.activeDotWidth : ProductDimens.dotSize,
          height: ProductDimens.dotSize,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : Colors.white.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(ProductDimens.dotSize),
            border: isActive
                ? null
                : Border.all(color: AppColors.textSecondary.withValues(alpha: 0.3)),
          ),
        );
      }),
    );
  }
}

class _ProductDetailContent extends StatelessWidget {
  final Product product;
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  const _ProductDetailContent({
    required this.product,
    required this.isExpanded,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CategoryAndDiscountRow(product: product),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            product.name,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          ProductRatingRow(
            rating: product.rating,
            reviewCountText: product.formattedReviewCount,
            iconSize: 18,
            fontSize: 13.5,
            showReviewSuffix: true,
          ),
          const SizedBox(height: AppSizes.paddingM),
          ProductPriceBlock(
            product: product,
            priceFontSize: 22,
            originalFontSize: 14,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSizes.paddingM),
            child: Divider(height: 1, color: AppColors.divider),
          ),
          _ExpandableDescription(
            description: product.description,
            isExpanded: isExpanded,
            onToggleExpand: onToggleExpand,
          ),
        ],
      ),
    );
  }
}

class _CategoryAndDiscountRow extends StatelessWidget {
  final Product product;

  const _CategoryAndDiscountRow({required this.product});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSizes.paddingS,
      runSpacing: AppSizes.paddingXS,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingS,
            vertical: AppSizes.paddingXS,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(ProductDimens.badgeRadius),
          ),
          child: Text(
            product.category,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ),
        if (product.hasDiscount)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingS,
              vertical: AppSizes.paddingXS,
            ),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(ProductDimens.badgeRadius),
            ),
            child: Text(
              '-${product.discountPercent}%',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

class _ExpandableDescription extends StatelessWidget {
  final String description;
  final bool isExpanded;
  final VoidCallback onToggleExpand;

  const _ExpandableDescription({
    required this.description,
    required this.isExpanded,
    required this.onToggleExpand,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mô tả',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSizes.paddingS),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topLeft,
          child: Text(
            description,
            maxLines: isExpanded ? null : ProductDimens.defaultDescMaxLines,
            overflow: isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: onToggleExpand,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(64, 40),
            ),
            child: Text(isExpanded ? 'Thu gọn' : 'Xem thêm'),
          ),
        ),
      ],
    );
  }
}

class _DetailBottomBar extends StatelessWidget {
  final VoidCallback onAddToCart;
  final VoidCallback onBuyNow;

  const _DetailBottomBar({
    required this.onAddToCart,
    required this.onBuyNow,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
              vertical: AppSizes.paddingS,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onAddToCart,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                    ),
                    child: const Text('Thêm vào giỏ'),
                  ),
                ),
                const SizedBox(width: AppSizes.paddingM),
                Expanded(
                  child: FilledButton(
                    onPressed: onBuyNow,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      ),
                    ),
                    child: const Text(
                      'Mua ngay',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
