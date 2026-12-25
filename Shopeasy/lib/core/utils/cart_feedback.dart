import 'package:flutter/material.dart';
import '../../features/cart/models/cart_store.dart';
import '../../features/cart/screens/cart_screen.dart';
import '../../features/product/models/product.dart';
import '../constants/app_colors.dart';

/// Điều hướng sang màn hình Giỏ hàng (GD 8).
void openCartScreen(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const CartScreen()),
  );
}

/// Thêm sản phẩm vào giỏ hàng kèm SnackBar phản hồi nhanh có nút "Xem giỏ".
void addToCartWithFeedback(BuildContext context, Product product) {
  CartStore.instance.addProduct(product);
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  // Giữ NavigatorState trước khi hiện SnackBar để tránh lỗi nếu user Back trước khi bấm "Xem giỏ".
  final NavigatorState navigator = Navigator.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text('Đã thêm "${product.name}" vào giỏ hàng'),
      backgroundColor: AppColors.success,
      duration: const Duration(seconds: 2),
      action: SnackBarAction(
        label: 'Xem giỏ',
        textColor: Colors.white,
        onPressed: () {
          if (!navigator.mounted) return;
          navigator.push(
            MaterialPageRoute<void>(builder: (_) => const CartScreen()),
          );
        },
      ),
    ),
  );
}
