import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:retail_app/core/constants/app_constants.dart';
import 'package:retail_app/domain/entities/cart_item.dart';
import 'package:retail_app/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final Future<SharedPreferences>? prefsFuture;
  final List<CartItem> _cartItems = [];

  // El carrito se lee de disco en la primera operación, no en el constructor,
  // para no bloquear el arranque.
  Future<void>? _loadedFromStorage;

  CartRepositoryImpl({this.prefsFuture});

  Future<void> _ensureLoaded() {
    return _loadedFromStorage ??= _loadCartFromStorage();
  }

  Future<void> _loadCartFromStorage() async {
    final prefs = await prefsFuture;
    final cartJson = prefs?.getString(PerformanceConstants.cartItemsKey);
    if (cartJson != null) {
      try {
        final List<dynamic> cartList = jsonDecode(cartJson);
        _cartItems
          ..clear()
          ..addAll(cartList.map(
            (item) => CartItem.fromJson(item as Map<String, dynamic>),
          ));
      } catch (_) {
        _cartItems.clear();
      }
    }
  }

  Future<void> _saveCartToStorage() async {
    final prefs = await prefsFuture;
    final cartJson =
        jsonEncode(_cartItems.map((item) => item.toJson()).toList());
    await prefs?.setString(
      PerformanceConstants.cartItemsKey,
      cartJson,
    );
  }

  @override
  Future<List<CartItem>> getCartItems() async {
    await _ensureLoaded();
    return List.unmodifiable(_cartItems);
  }

  @override
  Future<CartItem> addCartItem({
    required String productId,
    required int quantity,
    required double price,
    String? productName,
    String? imageUrl,
  }) async {
    await _ensureLoaded();
    final existingIndex =
        _cartItems.indexWhere((item) => item.productId == productId);

    CartItem item;
    if (existingIndex >= 0) {
      final existing = _cartItems[existingIndex];
      item = existing.copyWith(quantity: existing.quantity + quantity);
      _cartItems[existingIndex] = item;
    } else {
      item = CartItem(
        productId: productId,
        quantity: quantity,
        price: price,
        productName: productName ?? productId,
        imageUrl: imageUrl ?? '',
      );
      _cartItems.add(item);
    }

    await _saveCartToStorage();
    return item;
  }

  @override
  Future<CartItem> updateCartItem({
    required String cartItemId,
    required int quantity,
  }) async {
    await _ensureLoaded();
    final index = _cartItems.indexWhere((item) => item.productId == cartItemId);
    if (index < 0) {
      throw StateError(
          'No existe un elemento con id $cartItemId en el carrito');
    }

    final updated = _cartItems[index].copyWith(quantity: quantity);
    _cartItems[index] = updated;
    await _saveCartToStorage();
    return updated;
  }

  @override
  Future<void> removeCartItem(String cartItemId) async {
    await _ensureLoaded();
    _cartItems.removeWhere((item) => item.productId == cartItemId);
    await _saveCartToStorage();
  }

  @override
  Future<void> removeFromCart(String productId) async {
    await removeCartItem(productId);
  }

  @override
  Future<void> updateQuantity(String productId, int quantity) async {
    if (quantity <= 0) {
      await removeFromCart(productId);
      return;
    }
    await updateCartItem(cartItemId: productId, quantity: quantity);
  }

  @override
  Future<void> clearCart() async {
    _cartItems.clear();
    final prefs = await prefsFuture;
    await prefs?.remove(PerformanceConstants.cartItemsKey);
  }

  @override
  Future<int> getCartItemCount() async {
    await _ensureLoaded();
    return _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  @override
  Future<double> getCartTotal() async {
    await _ensureLoaded();
    return _cartItems.fold<double>(0.0, (sum, item) => sum + item.subtotal);
  }

  @override
  Future<bool> isInCart(String productId) async {
    await _ensureLoaded();
    return _cartItems.any((item) => item.productId == productId);
  }
}
