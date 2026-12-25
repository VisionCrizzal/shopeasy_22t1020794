import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/cart_feedback.dart';
import '../../../core/widgets/cart_badge_button.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../cart/models/cart_store.dart';
import '../widgets/product_catalog_view.dart';
import '../widgets/shop_account_and_favorites.dart';

/// GD 6 · Màn hình Danh sách sản phẩm hoàn chỉnh với Tìm kiếm, FilterChip, Lưới GD 5 và NavigationBar 3 mục.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  int _selectedTab = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _focusSearchInput() {
    if (_selectedTab != 0) {
      setState(() => _selectedTab = 0);
    }
    _searchFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text(
            AppStrings.appName,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              tooltip: 'Tìm kiếm',
              onPressed: _focusSearchInput,
              icon: const Icon(Icons.search_rounded),
            ),
            CartBadgeButton(
              listenable: CartStore.instance,
              countBuilder: () => CartStore.instance.totalQuantity,
              onPressed: () => openCartScreen(context),
            ),
          ],
        ),
        body: ResponsiveCenter(
          child: IndexedStack(
          index: _selectedTab,
          children: [
            ProductCatalogView(
              searchController: _searchController,
              searchFocusNode: _searchFocusNode,
              heroTagPrefix: 'gd6_list',
            ),
            FavoriteProductsView(
              heroTagPrefix: 'gd6_fav',
              onExploreProducts: () => setState(() => _selectedTab = 0),
            ),
            const ShopAccountView(),
          ],
        ),
        ),
        bottomNavigationBar: _CatalogNavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: (int index) =>
              setState(() => _selectedTab = index),
        ),
      ),
    );
  }
}

class _CatalogNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _CatalogNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: selectedIndex,
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryLight,
      onDestinationSelected: onDestinationSelected,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.storefront_outlined),
          selectedIcon: Icon(Icons.storefront_rounded, color: AppColors.primary),
          label: 'Sản phẩm',
        ),
        NavigationDestination(
          icon: Icon(Icons.favorite_outline_rounded),
          selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.primary),
          label: 'Yêu thích',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded, color: AppColors.primary),
          label: 'Tài khoản',
        ),
      ],
    );
  }
}
