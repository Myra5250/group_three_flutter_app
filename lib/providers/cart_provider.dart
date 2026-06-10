import 'package:flutter/material.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartModel> _items = {};

  List<CartModel> get items => _items.values.toList();

  int get totalItems {
    int total = 0;
    _items.forEach((key, cartItem) {
      total += cartItem.quantity;
    });
    return total;
  }

  double get totalPrice {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.totalPrice;
    });
    return total;
  }

  bool get isEmpty => _items.isEmpty;

  void addToCart(Product product, {int quantity = 1}) {
    final productIdStr = product.id.toString();
    if (_items.containsKey(productIdStr)) {
      _items.update(
        productIdStr,
        (existing) => CartModel(
          id: existing.id,
          productId: existing.productId,
          name: existing.name,
          price: existing.price,
          imageUrl: existing.imageUrl,
          quantity: existing.quantity + quantity,
        ),
      );
    } else {
      double price = 0.0;
      final priceStr = product.formattedPrice.replaceAll(RegExp(r'[^0-9.]'), '');
      price = double.tryParse(priceStr) ?? 0.0;

      _items.putIfAbsent(
        productIdStr,
        () => CartModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          productId: productIdStr,
          name: product.name,
          price: price,
          imageUrl: product.image ?? '',
          quantity: quantity,
        ),
      );
    }
    notifyListeners();
  }

  void removeFromCart(String productId) {
    if (_items.containsKey(productId)) {
      _items.remove(productId);
      notifyListeners();
    }
  }

  void updateQuantity(String productId, int quantity) {
    if (_items.containsKey(productId)) {
      if (quantity <= 0) {
        _items.remove(productId);
      } else {
        _items.update(
          productId,
          (existing) => CartModel(
            id: existing.id,
            productId: existing.productId,
            name: existing.name,
            price: existing.price,
            imageUrl: existing.imageUrl,
            quantity: quantity,
          ),
        );
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
