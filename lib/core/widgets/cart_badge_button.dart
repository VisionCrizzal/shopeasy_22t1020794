import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Nút icon Giỏ hàng kèm huy hiệu số lượng (Badge) tự cập nhật qua Store.
class CartBadgeButton extends StatelessWidget {
  final Listenable listenable;
  final int Function() countBuilder;
  final VoidCallback onPressed;

  const CartBadgeButton({
    super.key,
    required this.listenable,
    required this.countBuilder,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: listenable,
      builder: (BuildContext context, Widget? child) {
        final int count = countBuilder();
        return IconButton(
          tooltip: 'Giỏ hàng ($count)',
          onPressed: onPressed,
          icon: Badge(
            label: Text('$count'),
            backgroundColor:
                count > 0 ? AppColors.secondary : AppColors.textSecondary,
            textColor: Colors.white,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
        );
      },
    );
  }
}
