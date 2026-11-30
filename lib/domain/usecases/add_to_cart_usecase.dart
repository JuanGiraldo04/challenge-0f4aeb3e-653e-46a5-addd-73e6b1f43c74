import 'package:retail_app/domain/entities/cart_item.dart';
import 'package:retail_app/domain/repositories/cart_repository.dart';
import 'package:retail_app/core/utils/performance_monitor.dart';
import 'package:retail_app/core/constants/app_constants.dart';

class AddToCartUseCase {
  final CartRepository _cartRepository;
  final PerformanceMonitor _performanceMonitor;

  AddToCartUseCase({
    required CartRepository cartRepository,
    required PerformanceMonitor performanceMonitor,
  })  : _cartRepository = cartRepository,
        _performanceMonitor = performanceMonitor;

  Future<CartItem> execute({
    required String productId,
    required String productName,
    required double price,
    int quantity = 1,
    String? imageUrl,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      if (quantity <= 0) {
        throw ArgumentError('La cantidad debe ser mayor que cero');
      }

      final existingItems = await _cartRepository.getCartItems();
      final existingIndex = existingItems.indexWhere(
        (item) => item.productId == productId,
      );

      CartItem cartItem;

      if (existingIndex >= 0) {
        final existingItem = existingItems[existingIndex];
        final newQuantity = existingItem.quantity + quantity;

        cartItem = await _cartRepository.updateCartItem(
          cartItemId: existingItem.productId,
          quantity: newQuantity,
        );
      } else {
        cartItem = await _cartRepository.addCartItem(
          productId: productId,
          quantity: quantity,
          price: price,
          productName: productName,
          imageUrl: imageUrl,
        );
      }

      stopwatch.stop();
      _recordCartOperationMetrics(stopwatch.elapsed, productId);

      return cartItem;
    } catch (e) {
      stopwatch.stop();
      rethrow;
    }
  }

  void _recordCartOperationMetrics(Duration operationTime, String productId) {
    if (operationTime > PerformanceConstants.maxNetworkLatency) {
      _performanceMonitor.evaluateCurrentPerformance();
    }
  }

  Future<List<CartItem>> getCartItems() async {
    final stopwatch = Stopwatch()..start();

    try {
      final items = await _cartRepository.getCartItems();
      stopwatch.stop();
      return items;
    } catch (e) {
      stopwatch.stop();
      rethrow;
    }
  }

  Future<void> removeFromCart(String cartItemId) async {
    final stopwatch = Stopwatch()..start();

    try {
      await _cartRepository.removeCartItem(cartItemId);
      stopwatch.stop();
    } catch (e) {
      stopwatch.stop();
      rethrow;
    }
  }

  Future<CartItem> updateQuantity({
    required String cartItemId,
    required int quantity,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      if (quantity <= 0) {
        await _cartRepository.removeCartItem(cartItemId);
        stopwatch.stop();
        throw StateError('Artículo eliminado del carrito');
      }

      final updatedItem = await _cartRepository.updateCartItem(
        cartItemId: cartItemId,
        quantity: quantity,
      );

      stopwatch.stop();
      return updatedItem;
    } catch (e) {
      stopwatch.stop();
      rethrow;
    }
  }

  Future<double> calculateCartTotal() async {
    final stopwatch = Stopwatch()..start();

    try {
      final items = await _cartRepository.getCartItems();

      double total = 0.0;
      for (final item in items) {
        total += item.price * item.quantity;
      }

      stopwatch.stop();
      return total;
    } catch (e) {
      stopwatch.stop();
      rethrow;
    }
  }

  Future<int> getCartItemCount() async {
    final items = await _cartRepository.getCartItems();
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  Future<void> clearCart() async {
    final stopwatch = Stopwatch()..start();

    try {
      await _cartRepository.clearCart();
      stopwatch.stop();
    } catch (e) {
      stopwatch.stop();
      rethrow;
    }
  }
}
