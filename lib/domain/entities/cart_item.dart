import 'package:retail_app/domain/entities/product.dart';

// Se construye con un `Product` o con campos planos (productId, productName,
// price, imageUrl); el `Product` faltante se deriva de los campos planos.
class CartItem {
  final String productId;
  final String productName;
  final double price;
  final String imageUrl;
  final int quantity;
  final Product product;

  CartItem({
    required this.productId,
    required this.quantity,
    String? productName,
    double? price,
    String? imageUrl,
    Product? product,
  })  : assert(
          product != null || productName != null,
          'Se requiere un Product o, al menos, productName para crear un CartItem',
        ),
        product = product ??
            Product(
              id: productId,
              name: productName ?? '',
              description: '',
              price: price ?? 0.0,
              imageUrl: imageUrl ?? '',
              stock: quantity,
              rating: 0.0,
              category: '',
            ),
        productName = productName ?? product?.name ?? '',
        price = price ?? product?.price ?? 0.0,
        imageUrl = imageUrl ?? product?.imageUrl ?? '';

  double get subtotal => price * quantity;

  double get totalWeight => product.metadata?['weight'] != null
      ? (product.metadata!['weight'] as num).toDouble() * quantity
      : 0.0;

  bool get canIncreaseQuantity => quantity < product.stock;

  bool get canDecreaseQuantity => quantity > 1;

  CartItem copyWith({
    String? productId,
    String? productName,
    double? price,
    String? imageUrl,
    int? quantity,
    Product? product,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      quantity: quantity ?? this.quantity,
      product: product ?? this.product,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'price': price,
      'imageUrl': imageUrl,
      'quantity': quantity,
      'product': product.toJson(),
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'];
    return CartItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String?,
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      imageUrl: json['imageUrl'] as String?,
      quantity: json['quantity'] as int,
      product: productJson != null
          ? Product.fromJson(productJson as Map<String, dynamic>)
          : null,
    );
  }

  @override
  String toString() {
    return 'CartItem(productId: $productId, productName: $productName, '
        'quantity: $quantity, price: $price)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem && other.productId == productId;
  }

  @override
  int get hashCode => productId.hashCode;
}
