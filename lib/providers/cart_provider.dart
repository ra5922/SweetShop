// lib/providers/cart_provider.dart
import 'package:flutter/material.dart';
import '../models/app_models.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get itemCount => _items.length;
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0, (sum, item) => sum + item.subtotal);
  double get deliveryFee => subtotal > 500 ? 0 : 40;
  double get total => subtotal + deliveryFee;

  // ── Check if product (with optional variant) is in cart ──
  bool isInCart(String productId) =>
      _items.any((i) => i.product.id == productId);

  bool isInCartWithVariant(String productId, String? variantWeight) =>
      _items.any((i) =>
          i.product.id == productId &&
          i.selectedVariant?.weight == variantWeight);

  int quantityOf(String productId) {
    final matches = _items.where((i) => i.product.id == productId);
    if (matches.isEmpty) return 0;
    return matches.fold(0, (sum, i) => sum + i.quantity);
  }

  int quantityOfVariant(String productId, String? variantWeight) {
    final matches = _items.where((i) =>
        i.product.id == productId &&
        i.selectedVariant?.weight == variantWeight);
    if (matches.isEmpty) return 0;
    return matches.first.quantity;
  }

  // ── Add item with optional variant ──
  void addItem(Product product) => addItemWithVariant(product, null);

  void addItemWithVariant(Product product, ProductVariant? variant) {
    final idx = _items.indexWhere((i) =>
        i.product.id == product.id &&
        i.selectedVariant?.weight == variant?.weight);

    if (idx >= 0) {
      _items[idx].quantity++;
    } else {
      _items.add(CartItem(product: product, selectedVariant: variant));
    }
    notifyListeners();
  }

  // ── Remove ──
  void removeItem(String productId) {
    _items.removeWhere((i) => i.product.id == productId);
    notifyListeners();
  }

  void removeItemVariant(String productId, String? variantWeight) {
    _items.removeWhere((i) =>
        i.product.id == productId &&
        i.selectedVariant?.weight == variantWeight);
    notifyListeners();
  }

  // ── Decrease ──
  void decreaseQuantity(String productId) {
    final idx = _items.indexWhere((i) => i.product.id == productId);
    if (idx >= 0) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
    }
  }

  void decreaseQuantityVariant(String productId, String? variantWeight) {
    final idx = _items.indexWhere((i) =>
        i.product.id == productId &&
        i.selectedVariant?.weight == variantWeight);
    if (idx >= 0) {
      if (_items[idx].quantity > 1) {
        _items[idx].quantity--;
      } else {
        _items.removeAt(idx);
      }
      notifyListeners();
    }
  }

  // ── Increase ──
  void increaseQuantity(String productId) {
    final idx = _items.indexWhere((i) => i.product.id == productId);
    if (idx >= 0) {
      _items[idx].quantity++;
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  List<Map<String, dynamic>> get orderItems =>
      _items.map((i) => i.toOrderItem()).toList();
}