import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cart_feedback.dart';
import '../../../core/widgets/cart_badge_button.dart';
import '../../cart/models/cart_store.dart';
import '../data/mock_products.dart';
import '../models/favorite_store.dart';
import '../widgets/responsive_product_grid.dart';

/// Màn hình trưng bày riêng bài GD 5 (ProductCard) để kiểm tra nhanh trên MenuPage.
class ProductCardDemoScreen extends StatelessWidget {
  const ProductCardDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('GD 5 · Thẻ sản phẩm'),
          actions: [
            CartBadgeButton(
              listenable: CartStore.instance,
              countBuilder: () => CartStore.instance.totalQuantity,
              onPressed: () => openCartScreen(context),
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: FavoriteStore.instance,
          builder: (BuildContext context, Widget? child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSizes.paddingM,
                    AppSizes.paddingM,
                    AppSizes.paddingM,
                    0,
                  ),
                  child: Text(
                    'Kiểm tra độ ổn định bố cục khi tên ngắn/dài và có/không giảm giá:',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ),
                Expanded(
                  child: ResponsiveProductGrid(
                    products: MockProducts.all.take(4).toList(),
                    heroTagPrefix: 'gd5_demo',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
