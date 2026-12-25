import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/responsive_center.dart';
import '../../product/screens/product_detail_screen.dart';
import '../../product/screens/product_list_screen.dart';
import '../models/cart_item.dart';
import '../models/cart_store.dart';
import '../widgets/cart_item_tile.dart';
import '../widgets/cart_summary_bar.dart';

/// GD 8 · Màn hình Giỏ hàng với Dismissible hoàn tác, tự tính freeship 500k và trạng thái rỗng.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _showUndoSnackBar(BuildContext context, RemovedCartEntry entry) {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Đã xóa "${entry.item.product.name}"'),
        action: SnackBarAction(
          label: 'Hoàn tác',
          onPressed: () => CartStore.instance.restoreEntry(entry),
        ),
      ),
    );
  }

  void _handleContinueShopping(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const ProductListScreen()),
    );
  }

  Future<void> _confirmCheckout(BuildContext context, CartStore store) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận đơn hàng'),
          content: Text(
            'Thanh toán ${store.totalQuantity} sản phẩm với tổng tiền '
            '${CurrencyFormatter.formatVnd(store.total)}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Đặt hàng'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      store.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đặt hàng thành công! Cảm ơn bạn đã mua sắm tại ShopEasy.'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final CartStore store = CartStore.instance;
    return Theme(
      data: AppTheme.lightTheme,
      child: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: Text('Giỏ hàng (${store.totalQuantity})')),
            body: store.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.shopping_cart_outlined,
                    title: 'Giỏ hàng đang trống',
                    description:
                        'Hãy chọn thêm những sản phẩm yêu thích để chuẩn bị đặt hàng nhé.',
                    actionLabel: 'Tiếp tục mua sắm',
                    onAction: () => _handleContinueShopping(context),
                  )
                : _CartFilledBody(
                    store: store,
                    onRemoved: (entry) => _showUndoSnackBar(context, entry),
                    onCheckout: () => _confirmCheckout(context, store),
                  ),
          );
        },
      ),
    );
  }
}

class _CartFilledBody extends StatelessWidget {
  final CartStore store;
  final ValueChanged<RemovedCartEntry> onRemoved;
  final VoidCallback onCheckout;

  const _CartFilledBody({
    required this.store,
    required this.onRemoved,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ResponsiveCenter(
            maxWidth: AppSizes.maxCompactWidth,
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              itemCount: store.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSizes.paddingS),
              itemBuilder: (BuildContext context, int index) {
                final CartItem item = store.items[index];
                return CartItemTile(
                  item: item,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(product: item.product),
                    ),
                  ),
                  onIncrement: () => store.increment(item.product.id),
                  onDecrement: () {
                    final RemovedCartEntry? removed = store.decrement(item.product.id);
                    if (removed != null) onRemoved(removed);
                  },
                  onDismissed: () {
                    final RemovedCartEntry? removed =
                        store.removeByProductId(item.product.id);
                    if (removed != null) onRemoved(removed);
                  },
                );
              },
            ),
          ),
        ),
        CartSummaryBar(
          subtotal: store.subtotal,
          shippingFee: store.shippingFee,
          total: store.total,
          amountToFreeShipping: store.amountToFreeShipping,
          onCheckout: onCheckout,
        ),
      ],
    );
  }
}
