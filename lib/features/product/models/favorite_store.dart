import 'package:flutter/foundation.dart';
import '../models/product.dart';

/// Quản lý trạng thái sản phẩm yêu thích dùng chung giữa GD 5, GD 6, GD 7 và HomeScreen.
class FavoriteStore extends ChangeNotifier {
  FavoriteStore._();

  static final FavoriteStore instance = FavoriteStore._();

  final Set<String> _favoriteIds = {'sp-01', 'sp-03'};

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  int get count => _favoriteIds.length;

  void toggle(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  List<Product> filterFavorites(List<Product> allProducts) {
    return allProducts.where((p) => _favoriteIds.contains(p.id)).toList();
  }
}
