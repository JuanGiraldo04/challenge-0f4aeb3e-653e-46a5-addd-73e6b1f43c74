import 'package:retail_app/domain/entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({
    bool forceRefresh = false,
    int? limit,
    String? category,
  });

  Future<Product?> getProductById(String id);

  Future<List<Product>> getProductsByCategory(String category);

  Future<List<Product>> searchProducts(String query);

  Future<void> clearCache();
}
