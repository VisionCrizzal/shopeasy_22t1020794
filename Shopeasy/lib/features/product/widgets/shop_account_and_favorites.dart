import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/cart_feedback.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../auth/models/mock_auth_store.dart';
import '../../auth/screens/login_screen.dart';
import '../../auth/screens/register_screen.dart';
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
    return ValueListenableBuilder<MockAccount?>(
      valueListenable: MockAuthStore.currentAccount,
      builder: (BuildContext context, MockAccount? account, Widget? child) {
        return ResponsiveCenter(
          maxWidth: AppSizes.maxCompactWidth,
          child: ListView(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            children: [
              _AccountHeaderCard(account: account),
              const SizedBox(height: AppSizes.paddingM),
              _AccountShortcutsCard(account: account),
            ],
          ),
        );
      },
    );
  }
}

void _openLoginScreen(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const LoginScreen(popOnSuccess: true),
    ),
  );
}

void _openRegisterScreen(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const RegisterScreen(popLoginOnSuccess: true),
    ),
  );
}

class _AccountHeaderCard extends StatelessWidget {
  final MockAccount? account;

  const _AccountHeaderCard({required this.account});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _AccountIdentityRow(account: account),
            if (account == null) ...[
              const SizedBox(height: AppSizes.paddingM),
              const _GuestAuthActions(),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountIdentityRow extends StatelessWidget {
  final MockAccount? account;

  const _AccountIdentityRow({required this.account});

  @override
  Widget build(BuildContext context) {
    final MockAccount? current = account;
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primaryLight,
          child: Icon(
            current != null
                ? Icons.person_rounded
                : Icons.person_outline_rounded,
            size: 30,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: AppSizes.paddingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                current?.fullName ?? 'Khách mua sắm',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSizes.paddingXS),
              Text(
                current?.email ??
                    'Đăng nhập để lưu phiên mua sắm và quản lý tài khoản.',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GuestAuthActions extends StatelessWidget {
  const _GuestAuthActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _openLoginScreen(context),
            icon: const Icon(Icons.login_rounded, size: AppSizes.iconS),
            label: const Text('Đăng nhập'),
          ),
        ),
        const SizedBox(width: AppSizes.paddingS),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _openRegisterScreen(context),
            icon: const Icon(Icons.person_add_outlined, size: AppSizes.iconS),
            label: const Text('Đăng ký'),
          ),
        ),
      ],
    );
  }
}

class _AccountShortcutsCard extends StatelessWidget {
  final MockAccount? account;

  const _AccountShortcutsCard({required this.account});

  void _handleLogout(BuildContext context) {
    MockAuthStore.logout();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đã đăng xuất thành công'),
        backgroundColor: AppColors.success,
      ),
    );
  }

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
            title: const Text('Cài đặt ứng dụng'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const SettingsScreen(popLoginOnSuccess: true),
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          if (account == null)
            ListTile(
              leading: const Icon(Icons.login_rounded, color: AppColors.secondary),
              title: const Text('Đăng nhập tài khoản'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _openLoginScreen(context),
            )
          else ...[
            ListTile(
              leading: const Icon(Icons.switch_account_outlined, color: AppColors.primary),
              title: const Text('Đổi tài khoản'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _openLoginScreen(context),
            ),
            const Divider(height: 1, color: AppColors.divider),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.error),
              title: const Text(
                'Đăng xuất',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () => _handleLogout(context),
            ),
          ],
        ],
      ),
    );
  }
}
