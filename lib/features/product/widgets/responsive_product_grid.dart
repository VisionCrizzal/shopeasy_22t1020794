import 'package:flutter/material.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/cart_feedback.dart';
import '../constants/product_dimens.dart';
import '../models/favorite_store.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import 'product_card.dart';

/// Lưới sản phẩm thích ứng theo chiều rộng màn hình, tái dùng ProductCard (GD 5 & GD 6).
class ResponsiveProductGrid extends StatelessWidget {
  final List<Product> products;
  final String heroTagPrefix;
  final bool shrinkWrap;
  final ScrollPhysics? physics;
  final EdgeInsetsGeometry padding;

  const ResponsiveProductGrid({
    super.key,
    required this.products,
    required this.heroTagPrefix,
    this.shrinkWrap = false,
    this.physics,
    this.padding = const EdgeInsets.all(AppSizes.paddingM),
  });

  int _columnCountForWidth(double width) {
    if (width >= ProductDimens.desktopBreakpoint) return 4;
    if (width >= ProductDimens.tabletBreakpoint) return 3;
    return 2;
  }

  void _openProductDetail(BuildContext context, Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(
          product: product,
          heroTag: '${heroTagPrefix}_${product.id}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double textScale =
        MediaQuery.textScalerOf(context).scale(1.0).clamp(1.0, 1.4);
    final double cardExtent =
        (ProductDimens.cardBaseExtent * textScale).ceilToDouble();

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final int crossAxisCount = _columnCountForWidth(constraints.maxWidth);
        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          padding: padding,
          itemCount: products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: ProductDimens.gridSpacing,
            mainAxisSpacing: ProductDimens.gridSpacing,
            mainAxisExtent: cardExtent,
          ),
          itemBuilder: (BuildContext context, int index) {
            final Product product = products[index];
            return ProductCard(
              product: product,
              isFavorite: FavoriteStore.instance.isFavorite(product.id),
              heroTagPrefix: heroTagPrefix,
              onTap: () => _openProductDetail(context, product),
              onFavoriteToggle: () => FavoriteStore.instance.toggle(product.id),
              onAddToCart: () => addToCartWithFeedback(context, product),
            );
          },
        );
      },
    );
  }
}
