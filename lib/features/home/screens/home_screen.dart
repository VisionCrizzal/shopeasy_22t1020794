import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cart_feedback.dart';
import '../../../core/widgets/cart_badge_button.dart';
import '../../cart/models/cart_store.dart';
import '../../product/data/mock_products.dart';
import '../../product/models/favorite_store.dart';
import '../../product/widgets/product_catalog_view.dart';
import '../../product/widgets/responsive_product_grid.dart';
import '../../product/widgets/shop_account_and_favorites.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ValueNotifier<String> _categoryNotifier =
      ValueNotifier<String>(MockProducts.categories.first);
  int _currentIndex = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _categoryNotifier.dispose();
    super.dispose();
  }

  void _openCatalogSearch() {
    setState(() => _currentIndex = 1);
    _searchFocusNode.requestFocus();
  }

  void _openCategoryTab(String category) {
    _categoryNotifier.value = category;
    setState(() => _currentIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        appBar: AppBar(
          title: const Row(
            children: [
              Icon(
                Icons.shopping_bag_rounded,
                color: AppColors.primary,
                size: AppSizes.iconM,
              ),
              SizedBox(width: AppSizes.paddingS),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Tìm kiếm',
              onPressed: _openCatalogSearch,
            ),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Thông báo',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chưa có thông báo mới')),
                );
              },
            ),
            CartBadgeButton(
              listenable: CartStore.instance,
              countBuilder: () => CartStore.instance.totalQuantity,
              onPressed: () => openCartScreen(context),
            ),
          ],
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: [
            _HomeTabContent(
              onViewAllProducts: () =>
                  _openCategoryTab(MockProducts.categories.first),
              onSelectCategory: _openCategoryTab,
            ),
            ProductCatalogView(
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              heroTagPrefix: 'home_catalog',
              categoryNotifier: _categoryNotifier,
            ),
            FavoriteProductsView(
              heroTagPrefix: 'home_fav',
              onExploreProducts: () =>
                  _openCategoryTab(MockProducts.categories.first),
            ),
            const ShopAccountView(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          backgroundColor: AppColors.surface,
          indicatorColor: AppColors.primaryLight,
          onDestinationSelected: (int index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppColors.primary),
              label: 'Trang chủ',
            ),
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category, color: AppColors.primary),
              label: 'Danh mục',
            ),
            NavigationDestination(
              icon: Icon(Icons.favorite_outline),
              selectedIcon: Icon(Icons.favorite, color: AppColors.primary),
              label: 'Yêu thích',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person, color: AppColors.primary),
              label: 'Cá nhân',
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTabContent extends StatelessWidget {
  final VoidCallback onViewAllProducts;
  final ValueChanged<String> onSelectCategory;

  const _HomeTabContent({
    required this.onViewAllProducts,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      children: [
        const _HomeWelcomeBanner(),
        const SizedBox(height: AppSizes.paddingL),
        const Text(
          'Danh mục nổi bật',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        _FeaturedCategoriesRow(onSelectCategory: onSelectCategory),
        const SizedBox(height: AppSizes.paddingL),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Sản phẩm mới nhất',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: onViewAllProducts,
              child: const Text('Xem tất cả'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _FeaturedProductsSection(),
      ],
    );
  }
}

class _HomeWelcomeBanner extends StatelessWidget {
  const _HomeWelcomeBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.welcome,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: AppSizes.paddingS),
          Text(
            'Đồ án ứng dụng thương mại điện tử xuyên suốt học phần\n${AppStrings.studentInfo}',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _FeaturedCategoriesRow extends StatelessWidget {
  final ValueChanged<String> onSelectCategory;

  const _FeaturedCategoriesRow({required this.onSelectCategory});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CategoryItem(
            icon: Icons.phone_iphone_rounded,
            label: 'Điện thoại',
            onTap: () => onSelectCategory('Điện thoại'),
          ),
          _CategoryItem(
            icon: Icons.laptop_chromebook_rounded,
            label: 'Laptop',
            onTap: () => onSelectCategory('Laptop'),
          ),
          _CategoryItem(
            icon: Icons.devices_other_rounded,
            label: 'Phụ kiện',
            onTap: () => onSelectCategory('Phụ kiện'),
          ),
          _CategoryItem(
            icon: Icons.watch_rounded,
            label: 'Đồng hồ',
            onTap: () => onSelectCategory('Đồng hồ'),
          ),
          _CategoryItem(
            icon: Icons.headphones_rounded,
            label: 'Âm thanh',
            onTap: () => onSelectCategory('Âm thanh'),
          ),
        ],
      ),
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CategoryItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSizes.paddingM),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingXS),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.primaryLight,
                child: Icon(
                  icon,
                  color: AppColors.primary,
                  size: AppSizes.iconM,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeaturedProductsSection extends StatelessWidget {
  const _FeaturedProductsSection();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: FavoriteStore.instance,
      builder: (BuildContext context, Widget? child) {
        return ResponsiveProductGrid(
          products: MockProducts.all.take(4).toList(),
          heroTagPrefix: 'home_featured',
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
        );
      },
    );
  }
}
