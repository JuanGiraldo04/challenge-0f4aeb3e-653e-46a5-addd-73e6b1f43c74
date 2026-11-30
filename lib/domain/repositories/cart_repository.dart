import 'package:retail_app/domain/entities/cart_item.dart';

abstract class CartRepository {
  Future<List<CartItem>> getCartItems();

  Future<CartItem> addCartItem({
    required String productId,
    required int quantity,
    required double price,
    String? productName,
    String? imageUrl,
  });

  Future<CartItem> updateCartItem({
    required String cartItemId,
    required int quantity,
  });

  Future<void> removeCartItem(String cartItemId);

  Future<void> removeFromCart(String productId);

  Future<void> updateQuantity(String productId, int quantity);

  Future<void> clearCart();

  Future<int> getCartItemCount();

  Future<double> getCartTotal();

  Future<bool> isInCart(String productId);
}
