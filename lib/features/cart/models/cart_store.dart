import 'package:flutter/foundation.dart';
import '../../product/constants/product_dimens.dart';
import '../../product/data/mock_products.dart';
import '../../product/models/product.dart';
import 'cart_item.dart';

/// Kết quả khi xóa hoặc giảm số lượng về 0 để hỗ trợ Hoàn tác bằng SnackBar.
class RemovedCartEntry {
  final int index;
  final CartItem item;

  const RemovedCartEntry({
    required this.index,
    required this.item,
  });
}

/// Store giỏ hàng chia sẻ bằng Flutter core ChangeNotifier (chưa dùng package Chương 6).
class CartStore extends ChangeNotifier {
  CartStore._() {
    _seedInitialItems();
  }

  static final CartStore instance = CartStore._();

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalQuantity =>
      _items.fold(0, (int sum, CartItem item) => sum + item.quantity);

  int get subtotal =>
      _items.fold(0, (int sum, CartItem item) => sum + item.lineTotal);

  bool get isEmpty => _items.isEmpty;

  bool get isFreeShipping =>
      subtotal >= ProductDimens.freeShippingThreshold || subtotal == 0;

  int get shippingFee =>
      subtotal == 0 || subtotal >= ProductDimens.freeShippingThreshold
          ? 0
          : ProductDimens.defaultShippingFee;

  int get total => subtotal + shippingFee;

  int get amountToFreeShipping {
    if (subtotal == 0 || subtotal >= ProductDimens.freeShippingThreshold) {
      return 0;
    }
    return ProductDimens.freeShippingThreshold - subtotal;
  }

  void _seedInitialItems() {
    _items
      ..clear()
      ..addAll([
        CartItem(product: MockProducts.all[0], quantity: 1),
        CartItem(product: MockProducts.all[2], quantity: 1),
        CartItem(product: MockProducts.all[4], quantity: 1),
      ]);
  }

  void addProduct(Product product, {int quantity = 1}) {
    final int index = _items.indexWhere((e) => e.product.id == product.id);
    if (index >= 0) {
      final CartItem existing = _items[index];
      _items[index] = existing.copyWith(quantity: existing.quantity + quantity);
    } else {
      _items.add(CartItem(product: product, quantity: quantity));
    }
    notifyListeners();
  }

  void increment(String productId) {
    final int index = _items.indexWhere((e) => e.product.id == productId);
    if (index < 0) return;
    _items[index] = _items[index].copyWith(quantity: _items[index].quantity + 1);
    notifyListeners();
  }

  /// Giảm 1 đơn vị; nếu số lượng về 0 thì xóa khỏi giỏ và trả về entry để hoàn tác.
  RemovedCartEntry? decrement(String productId) {
    final int index = _items.indexWhere((e) => e.product.id == productId);
    if (index < 0) return null;

    final CartItem current = _items[index];
    if (current.quantity <= 1) {
      final CartItem removed = _items.removeAt(index);
      notifyListeners();
      return RemovedCartEntry(index: index, item: removed);
    }

    _items[index] = current.copyWith(quantity: current.quantity - 1);
    notifyListeners();
    return null;
  }

  RemovedCartEntry? removeByProductId(String productId) {
    final int index = _items.indexWhere((e) => e.product.id == productId);
    if (index < 0) return null;
    final CartItem removed = _items.removeAt(index);
    notifyListeners();
    return RemovedCartEntry(index: index, item: removed);
  }

  void restoreEntry(RemovedCartEntry entry) {
    final int existingIndex =
        _items.indexWhere((e) => e.product.id == entry.item.product.id);
    if (existingIndex >= 0) {
      final CartItem existing = _items[existingIndex];
      _items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + entry.item.quantity,
      );
    } else {
      final int safeIndex = entry.index.clamp(0, _items.length);
      _items.insert(safeIndex, entry.item);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  void resetDemoItems() {
    _seedInitialItems();
    notifyListeners();
  }
}
