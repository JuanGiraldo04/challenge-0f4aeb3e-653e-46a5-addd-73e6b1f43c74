import 'package:dio/dio.dart';
import 'package:retail_app/core/constants/app_constants.dart';
import 'package:retail_app/domain/entities/product.dart';
import 'package:retail_app/domain/repositories/product_repository.dart';
import 'package:retail_app/data/models/product_model.dart';
import 'package:retail_app/data/datasources/product_remote_datasource.dart';
import 'package:retail_app/data/datasources/local_cache_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final LocalCacheDataSource localCacheDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localCacheDataSource,
  });

  Product _toEntity(ProductModel model) {
    return Product(
      id: model.id,
      name: model.name,
      description: model.description,
      price: model.price,
      imageUrl: model.imageUrl,
      stock: model.stock,
      rating: model.rating,
      category: model.category,
      metadata: model.metadata,
    );
  }

  List<Product> _toEntityList(List<ProductModel> models) =>
      models.map(_toEntity).toList();

  @override
  Future<List<Product>> getProducts({
    bool forceRefresh = false,
    int? limit,
    String? category,
  }) async {
    try {
      if (!forceRefresh) {
        final cachedProducts = await localCacheDataSource.getCachedProducts();
        if (cachedProducts != null && cachedProducts.isNotEmpty) {
          final isValid = await localCacheDataSource.isCacheValid(
            maxAgeInDays: PerformanceConstants.cacheDurationInDays,
          );
          if (isValid) {
            return _filter(_toEntityList(cachedProducts), limit, category);
          }
        }
      }

      // cacheProducts ya persiste también la marca de tiempo de la caché.
      final remoteProducts = await remoteDataSource.getProducts();
      await localCacheDataSource.cacheProducts(remoteProducts);
      return _filter(_toEntityList(remoteProducts), limit, category);
    } on DioException catch (e) {
      final cachedProducts = await localCacheDataSource.getCachedProducts();
      if (cachedProducts != null && cachedProducts.isNotEmpty) {
        return _filter(_toEntityList(cachedProducts), limit, category);
      }
      throw _mapDioError(e);
    } catch (e) {
      throw ProductRepositoryException('Failed to fetch products: $e');
    }
  }

  List<Product> _filter(List<Product> products, int? limit, String? category) {
    var result = products;
    if (category != null && category.isNotEmpty) {
      result = result.where((p) => p.category == category).toList();
    }
    if (limit != null && result.length > limit) {
      result = result.sublist(0, limit);
    }
    return result;
  }

  @override
  Future<Product?> getProductById(String id) async {
    try {
      final cachedProducts = await localCacheDataSource.getCachedProducts();
      if (cachedProducts != null) {
        for (final model in cachedProducts) {
          if (model.id == id) {
            return _toEntity(model);
          }
        }
      }
      final remote = await remoteDataSource.getProductById(id);
      return _toEntity(remote);
    } on DioException catch (e) {
      throw _mapDioError(e);
    } catch (e) {
      throw ProductRepositoryException('Failed to fetch product: $e');
    }
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    try {
      final allProducts = await getProducts();
      return allProducts.where((p) => p.category == category).toList();
    } catch (e) {
      throw ProductRepositoryException(
          'Failed to fetch products by category: $e');
    }
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    try {
      final allProducts = await getProducts();
      final lowercaseQuery = query.toLowerCase();
      return allProducts.where((p) {
        return p.name.toLowerCase().contains(lowercaseQuery) ||
            p.description.toLowerCase().contains(lowercaseQuery) ||
            p.category.toLowerCase().contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      throw ProductRepositoryException('Failed to search products: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    await localCacheDataSource.clearProductCache();
  }

  Exception _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ProductRepositoryException(
            'Connection timeout. Please check your internet connection.');
      case DioExceptionType.connectionError:
        return ProductRepositoryException(
            'No internet connection. Please check your network settings.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode ?? 0;
        if (statusCode == 404) {
          return ProductRepositoryException('Products not found.');
        } else if (statusCode >= 500) {
          return ProductRepositoryException(
              'Server error. Please try again later.');
        }
        return ProductRepositoryException(
            'Request failed with status: $statusCode');
      default:
        return ProductRepositoryException(
            'An unexpected error occurred: ${e.message}');
    }
  }
}

class ProductRepositoryException implements Exception {
  final String message;
  ProductRepositoryException(this.message);

  @override
  String toString() => 'ProductRepositoryException: $message';
}
