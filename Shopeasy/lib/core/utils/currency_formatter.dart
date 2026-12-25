/// Tiện ích định dạng tiền tệ VNĐ và số lượt đánh giá dùng chung toàn ứng dụng.
class CurrencyFormatter {
  CurrencyFormatter._();

  /// Định dạng số nguyên thành chuỗi tiền VNĐ, ví dụ: `21990000` -> `21.990.000 ₫`.
  static String formatVnd(int amount) {
    final bool isNegative = amount < 0;
    final String digits = amount.abs().toString();
    final StringBuffer buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      final int reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }

    final String formatted = '$buffer ₫';
    return isNegative ? '-$formatted' : formatted;
  }

  /// Rút gọn số lượt đánh giá, ví dụ: `1200` -> `1.2k`, `850` -> `850`.
  static String formatCount(int count) {
    if (count >= 1000) {
      final double thousands = count / 1000.0;
      final String formatted = thousands == thousands.roundToDouble()
          ? thousands.toStringAsFixed(0)
          : thousands.toStringAsFixed(1);
      return '${formatted}k';
    }
    return '$count';
  }
}
