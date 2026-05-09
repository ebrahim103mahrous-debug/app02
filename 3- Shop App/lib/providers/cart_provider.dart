import 'package:flutter/material.dart';

class CartItem {
  final String productId;
  final String cartKey; // productId + variant options key
  final String name;
  final double unitPrice;
  int quantity;
  final String? imageUrl;
  final Map<String, Map<String, dynamic>>? selectedOptions;

  CartItem({
    required this.productId,
    required this.cartKey,
    required this.name,
    required this.unitPrice,
    this.quantity = 1,
    this.imageUrl,
    this.selectedOptions,
  });

  double get totalPrice => unitPrice * quantity;

  String get optionsSummary {
    if (selectedOptions == null || selectedOptions!.isEmpty) return '';
    return selectedOptions!.entries
        .map((e) => '${e.key}: ${e.value['option']}')
        .join(' | ');
  }
}

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => {..._items};

  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      _items.values.fold(0.0, (sum, item) => sum + item.totalPrice);

  void addItem(
    String productId,
    String name,
    double price,
    String? imageUrl,
    int quantity, {
    Map<String, Map<String, dynamic>>? selectedOptions,
  }) {
    // إنشاء مفتاح فريد يشمل الخيارات المختارة
    String cartKey = productId;
    if (selectedOptions != null && selectedOptions.isNotEmpty) {
      final optStr = selectedOptions.entries
          .map((e) => '${e.key}:${e.value['option']}')
          .join(',');
      cartKey = '$productId-$optStr';
    }

    if (_items.containsKey(cartKey)) {
      _items.update(
        cartKey,
        (existing) => CartItem(
          productId: existing.productId,
          cartKey: cartKey,
          name: existing.name,
          unitPrice: existing.unitPrice,
          imageUrl: existing.imageUrl,
          quantity: existing.quantity + quantity,
          selectedOptions: existing.selectedOptions,
        ),
      );
    } else {
      _items.putIfAbsent(
        cartKey,
        () => CartItem(
          productId: productId,
          cartKey: cartKey,
          name: name,
          unitPrice: price,
          imageUrl: imageUrl,
          quantity: quantity,
          selectedOptions: selectedOptions,
        ),
      );
    }
    notifyListeners();
  }

  void updateQuantity(String cartKey, int quantity) {
    if (!_items.containsKey(cartKey)) return;
    if (quantity <= 0) {
      removeItem(cartKey);
      return;
    }
    _items.update(
      cartKey,
      (existing) => CartItem(
        productId: existing.productId,
        cartKey: cartKey,
        name: existing.name,
        unitPrice: existing.unitPrice,
        imageUrl: existing.imageUrl,
        quantity: quantity,
        selectedOptions: existing.selectedOptions,
      ),
    );
    notifyListeners();
  }

  void removeItem(String cartKey) {
    _items.remove(cartKey);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
