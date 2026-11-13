import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../constants/product_dimens.dart';
import '../data/mock_products.dart';
import '../models/favorite_store.dart';
import '../models/product.dart';
import 'responsive_product_grid.dart';

/// Khối tìm kiếm, lọc chip danh mục và lưới sản phẩm dùng chung cho GD 6 & HomeScreen.
class ProductCatalogView extends StatefulWidget {
  final TextEditingController? searchController;
  final FocusNode? searchFocusNode;
  final String heroTagPrefix;
  final ValueNotifier<String>? categoryNotifier;

  const ProductCatalogView({
    super.key,
    this.searchController,
    this.searchFocusNode,
    this.heroTagPrefix = 'catalog',
    this.categoryNotifier,
  });

  @override
  State<ProductCatalogView> createState() => _ProductCatalogViewState();
}

class _ProductCatalogViewState extends State<ProductCatalogView> {
  late final TextEditingController _controller;
  late final bool _ownsController;
  late String _selectedCategory;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _ownsController = widget.searchController == null;
    _controller = widget.searchController ?? TextEditingController();
    _searchQuery = _controller.text;
    _selectedCategory =
        widget.categoryNotifier?.value ?? MockProducts.categories.first;
    widget.categoryNotifier?.addListener(_onExternalCategoryChanged);
  }

  @override
  void didUpdateWidget(covariant ProductCatalogView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryNotifier != widget.categoryNotifier) {
      oldWidget.categoryNotifier?.removeListener(_onExternalCategoryChanged);
      widget.categoryNotifier?.addListener(_onExternalCategoryChanged);
      if (widget.categoryNotifier != null) {
        _selectedCategory = widget.categoryNotifier!.value;
      }
    }
  }

  @override
  void dispose() {
    widget.categoryNotifier?.removeListener(_onExternalCategoryChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onExternalCategoryChanged() {
    final String? nextCategory = widget.categoryNotifier?.value;
    if (nextCategory != null && nextCategory != _selectedCategory && mounted) {
      setState(() => _selectedCategory = nextCategory);
    }
  }

  List<Product> _filteredProducts() {
    final String normalizedQuery = _searchQuery.trim().toLowerCase();
    return MockProducts.all.where((Product product) {
      final bool matchesCategory = _selectedCategory == 'Tất cả' ||
          product.category == _selectedCategory;
      final bool matchesSearch = normalizedQuery.isEmpty ||
          product.name.toLowerCase().contains(normalizedQuery) ||
          product.category.toLowerCase().contains(normalizedQuery);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _selectCategory(String category) {
    if (widget.categoryNotifier != null &&
        widget.categoryNotifier!.value != category) {
      widget.categoryNotifier!.value = category;
    }
    setState(() => _selectedCategory = category);
  }

  void _resetFilters() {
    _controller.clear();
    final String firstCategory = MockProducts.categories.first;
    if (widget.categoryNotifier != null &&
        widget.categoryNotifier!.value != firstCategory) {
      widget.categoryNotifier!.value = firstCategory;
    }
    setState(() {
      _selectedCategory = firstCategory;
      _searchQuery = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> products = _filteredProducts();

    return Column(
      children: [
        _CatalogSearchField(
          controller: _controller,
          focusNode: widget.searchFocusNode,
          query: _searchQuery,
          onChanged: (String value) => setState(() => _searchQuery = value),
          onClear: () {
            _controller.clear();
            setState(() => _searchQuery = '');
          },
        ),
        _CategoryFilterBar(
          categories: MockProducts.categories,
          selectedCategory: _selectedCategory,
          onSelected: _selectCategory,
        ),
        Expanded(
          child: products.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.search_off_rounded,
                  title: 'Không tìm thấy sản phẩm',
                  description:
                      'Không có mặt hàng nào khớp với bộ lọc hiện tại. Thử xóa bộ lọc nhé.',
                  actionLabel: 'Xóa bộ lọc',
                  onAction: _resetFilters,
                )
              : ListenableBuilder(
                  listenable: FavoriteStore.instance,
                  builder: (BuildContext context, Widget? child) {
                    return ResponsiveProductGrid(
                      products: products,
                      heroTagPrefix: widget.heroTagPrefix,
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _CatalogSearchField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _CatalogSearchField({
    required this.controller,
    this.focusNode,
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.paddingM,
        AppSizes.paddingS,
        AppSizes.paddingM,
        AppSizes.paddingS,
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Tìm sản phẩm...',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: query.isNotEmpty
              ? IconButton(
                  tooltip: 'Xóa từ khóa',
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded),
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingM,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(ProductDimens.searchBarRadius),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(ProductDimens.searchBarRadius),
            borderSide: const BorderSide(color: AppColors.divider),
          ),
        ),
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const _CategoryFilterBar({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: ProductDimens.categoryChipsHeight,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
        child: Row(
          children: categories.map((String category) {
            final bool isSelected = category == selectedCategory;
            return Padding(
              padding: const EdgeInsets.only(right: AppSizes.paddingS),
              child: FilterChip(
                label: Text(category),
                selected: isSelected,
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.divider,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
                onSelected: (_) => onSelected(category),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
