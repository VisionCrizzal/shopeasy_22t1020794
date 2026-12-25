import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/widgets/responsive_center.dart';

/// Bảng tổng kết tiền cố định dưới đáy màn hình Giỏ hàng (GD 8).
class CartSummaryBar extends StatelessWidget {
  final int subtotal;
  final int shippingFee;
  final int total;
  final int amountToFreeShipping;
  final VoidCallback onCheckout;

  const CartSummaryBar({
    super.key,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.amountToFreeShipping,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(top: BorderSide(color: AppColors.divider)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ResponsiveCenter(
          maxWidth: AppSizes.maxCompactWidth,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SummaryRow(
                  label: 'Tạm tính',
                  value: CurrencyFormatter.formatVnd(subtotal),
                ),
                const SizedBox(height: AppSizes.paddingXS),
                _SummaryRow(
                  label: 'Phí vận chuyển',
                  value: shippingFee == 0
                      ? 'Miễn phí'
                      : CurrencyFormatter.formatVnd(shippingFee),
                  valueColor: shippingFee == 0 ? AppColors.success : null,
                ),
                if (amountToFreeShipping > 0) _FreeShipHint(amount: amountToFreeShipping),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.paddingS),
                  child: Divider(height: 1, color: AppColors.divider),
                ),
                _SummaryRow(
                  label: 'Tổng cộng',
                  value: CurrencyFormatter.formatVnd(total),
                  isTotal: true,
                ),
                const SizedBox(height: AppSizes.paddingS),
                _CheckoutButton(onPressed: onCheckout),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckoutButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _CheckoutButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusM),
          ),
        ),
        child: const Text(
          'Thanh toán',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: valueColor ??
                (isTotal ? AppColors.secondary : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}

class _FreeShipHint extends StatelessWidget {
  final int amount;

  const _FreeShipHint({required this.amount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.paddingXS),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Mua thêm ${CurrencyFormatter.formatVnd(amount)} để được miễn phí vận chuyển',
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
