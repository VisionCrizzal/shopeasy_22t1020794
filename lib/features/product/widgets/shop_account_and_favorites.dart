import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/cart_feedback.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../auth/screens/login_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../data/mock_products.dart';
import '../models/favorite_store.dart';
import '../models/product.dart';
import 'responsive_product_grid.dart';

/// Tab Danh sách sản phẩm yêu thích dùng lại giữa GD 6 và HomeScreen.
class FavoriteProductsView extends StatelessWidget {
  final String heroTagPrefix;
  final VoidCallback onExploreProducts;

  const FavoriteProductsView({
    super.key,
    this.heroTagPrefix = 'favorites',
    required this.onExploreProducts,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavoriteStore.instance,
      builder: (BuildContext context, Widget? child) {
        final List<Product> favorites =
            FavoriteStore.instance.filterFavorites(MockProducts.all);

        if (favorites.isEmpty) {
          return EmptyStateWidget(
            icon: Icons.favorite_outline_rounded,
            title: 'Chưa có sản phẩm yêu thích',
            description:
                'Hãy chạm biểu tượng trái tim trên sản phẩm bạn quan tâm để lưu lại tại đây.',
            actionLabel: 'Khám phá sản phẩm',
            onAction: onExploreProducts,
          );
        }

        return ResponsiveProductGrid(
          products: favorites,
          heroTagPrefix: heroTagPrefix,
        );
      },
    );
  }
}

/// Tab Tài khoản & Cài đặt nhanh dùng cho NavigationBar 3 mục của GD 6 và tab Cá nhân.
class ShopAccountView extends StatelessWidget {
  const ShopAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      children: const [
        _AccountHeaderCard(),
        SizedBox(height: AppSizes.paddingM),
        _AccountShortcutsCard(),
      ],
    );
  }
}

class _AccountHeaderCard extends StatelessWidget {
  const _AccountHeaderCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(AppSizes.paddingM),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.primaryLight,
              child: Icon(Icons.person_rounded, size: 30, color: AppColors.primary),
            ),
            SizedBox(width: AppSizes.paddingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.studentInfo,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: AppSizes.paddingXS),
                  Text(
                    'admin@shopeasy.vn',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountShortcutsCard extends StatelessWidget {
  const _AccountShortcutsCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined, color: AppColors.primary),
            title: const Text('Giỏ hàng của tôi'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openCartScreen(context),
          ),
          const Divider(height: 1, color: AppColors.divider),
          ListTile(
            leading: const Icon(Icons.settings_outlined, color: AppColors.primary),
            title: const Text('Cài đặt ứng dụng (GD 4)'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          ListTile(
            leading: const Icon(Icons.login_rounded, color: AppColors.secondary),
            title: const Text('Đăng nhập / Đổi tài khoản (GD 1)'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
            ),
          ),
        ],
      ),
    );
  }
}
