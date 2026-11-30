import 'package:dio/dio.dart';
import '../models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts({int page = 1, int limit = 20});
  Future<ProductModel> getProductById(String id);
  Future<List<ProductModel>> searchProducts(String query);
  Future<List<ProductModel>> getProductsByCategory(String category);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;

  static const String _listFields =
      'id,title,description,category,price,rating,stock,thumbnail,images';

  ProductRemoteDataSourceImpl({required this.dio});

  @override
  Future<List<ProductModel>> getProducts({int page = 1, int limit = 20}) async {
    try {
      // DummyJSON pagina con `skip`/`limit`, no con `page`.
      final skip = (page - 1) * limit;
      final response = await dio.get(
        '/products',
        queryParameters: {
          'skip': skip < 0 ? 0 : skip,
          'limit': limit,
          'select': _listFields,
        },
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        return _parseProductList(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to load products: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Unexpected error loading products: $e');
    }
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    try {
      final response = await dio.get(
        '/products/$id',
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        return ProductModel.fromJson(_normalize(data as Map<String, dynamic>));
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Product not found: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Unexpected error loading product: $e');
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final response = await dio.get(
        '/products/search',
        queryParameters: {'q': query},
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        return _parseProductList(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Search failed: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Unexpected error searching products: $e');
    }
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      final response = await dio.get(
        '/products/category/$category',
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );

      if (response.statusCode == 200) {
        return _parseProductList(response.data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          message: 'Failed to load category products: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw _handleDioError(e);
    } catch (e) {
      throw Exception('Unexpected error loading category products: $e');
    }
  }

  // Acepta `{products: []}` (DummyJSON), `{data: []}` o una lista en la raíz.
  List<ProductModel> _parseProductList(dynamic body) {
    final List<dynamic> rawList;
    if (body is Map<String, dynamic>) {
      rawList = (body['products'] ?? body['data'] ?? const []) as List<dynamic>;
    } else if (body is List) {
      rawList = body;
    } else {
      rawList = const [];
    }

    return rawList
        .map((json) =>
            ProductModel.fromJson(_normalize(json as Map<String, dynamic>)))
        .toList();
  }

  // Adapta DummyJSON a `ProductModel`. `imageUrl` es el thumbnail (cards); la
  // imagen completa queda en `metadata['fullImageUrl']` para el detalle.
  Map<String, dynamic> _normalize(Map<String, dynamic> json) {
    final images = json['images'];
    final fullImage = images is List && images.isNotEmpty ? images.first : null;
    final imageUrl =
        json['imageUrl'] ?? json['image_url'] ?? json['thumbnail'] ?? fullImage;

    final metadata = <String, dynamic>{
      ...?(json['metadata'] as Map<String, dynamic>?),
      if (fullImage != null && fullImage != imageUrl) 'fullImageUrl': fullImage,
    };

    return {
      ...json,
      'id': json['id']?.toString() ?? '',
      'name': json['name'] ?? json['title'] ?? '',
      'imageUrl': imageUrl ?? '',
      if (metadata.isNotEmpty) 'metadata': metadata,
    };
  }

  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception(
            'Connection timeout. Please check your internet connection.');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 404) {
          return Exception('Product not found.');
        } else if (statusCode == 500) {
          return Exception('Server error. Please try again later.');
        }
        return Exception('Server error: $statusCode');
      case DioExceptionType.cancel:
        return Exception('Request cancelled.');
      case DioExceptionType.connectionError:
        return Exception('No internet connection.');
      default:
        return Exception('Network error: ${e.message}');
    }
  }
}
