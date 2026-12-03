import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  static const int maxQty = 99;

  final Map<int, CartItem> _items = <int, CartItem>{};

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;

  int get totalQuantity =>
      _items.values.fold<int>(0, (sum, i) => sum + i.quantity);

  double get totalPrice =>
      _items.values.fold<double>(0, (sum, i) => sum + i.subtotal);

  void add(ProductModel product, {int quantity = 1}) {
    final existing = _items[product.id];
    if (existing == null) {
      _items[product.id] = CartItem(
          product: product, quantity: quantity.clamp(1, maxQty).toInt());
    } else {
      existing.quantity = (existing.quantity + quantity).clamp(1, maxQty).toInt();
    }
    notifyListeners();
  }

  void setQuantity(int productId, int quantity) {
    final item = _items[productId];
    if (item == null) return;
    if (quantity <= 0) {
      _items.remove(productId);
    } else {
      item.quantity = quantity.clamp(1, maxQty).toInt();
    }
    notifyListeners();
  }

  void remove(int productId) {
    if (_items.remove(productId) != null) notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
