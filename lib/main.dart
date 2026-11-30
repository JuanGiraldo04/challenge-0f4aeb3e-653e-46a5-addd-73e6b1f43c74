import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/performance_monitor.dart';
import 'domain/repositories/product_repository.dart';
import 'domain/repositories/cart_repository.dart';
import 'domain/usecases/get_products_usecase.dart';
import 'domain/usecases/add_to_cart_usecase.dart';
import 'data/repositories/product_repository_impl.dart';
import 'data/repositories/cart_repository_impl.dart';
import 'data/datasources/product_remote_datasource.dart';
import 'data/datasources/local_cache_datasource.dart';
import 'presentation/viewmodels/product_viewmodel.dart';
import 'presentation/viewmodels/cart_viewmodel.dart';
import 'presentation/screens/product_list_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final dio = Dio(BaseOptions(
    baseUrl: NetworkConstants.baseUrl,
    connectTimeout: NetworkConstants.connectionTimeout,
    receiveTimeout: NetworkConstants.receiveTimeout,
  ));

  final performanceMonitor = PerformanceMonitor();

  // Sin await: leer las preferencias bloqueaba ~84 ms antes del primer frame.
  final prefsFuture = SharedPreferences.getInstance();

  final productRemoteDataSource = ProductRemoteDataSourceImpl(dio: dio);
  final localCacheDataSource =
      LocalCacheDataSourceImpl(prefsFuture: prefsFuture);

  final productRepository = ProductRepositoryImpl(
    remoteDataSource: productRemoteDataSource,
    localCacheDataSource: localCacheDataSource,
  );
  final cartRepository = CartRepositoryImpl(prefsFuture: prefsFuture);

  final getProductsUseCase = GetProductsUseCase(
    productRepository: productRepository,
    performanceMonitor: performanceMonitor,
  );
  final addToCartUseCase = AddToCartUseCase(
    cartRepository: cartRepository,
    performanceMonitor: performanceMonitor,
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<PerformanceMonitor>.value(value: performanceMonitor),
        ChangeNotifierProvider(
          create: (_) => ProductViewModel(
            getProductsUseCase: getProductsUseCase,
            productRepository: productRepository,
            performanceMonitor: performanceMonitor,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CartViewModel(
            addToCartUseCase: addToCartUseCase,
            cartRepository: cartRepository,
            performanceMonitor: performanceMonitor,
          ),
        ),
        Provider<ProductRepository>.value(value: productRepository),
        Provider<CartRepository>.value(value: cartRepository),
        Provider<Dio>.value(value: dio),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Retail App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const ProductListScreen(),
    );
  }
}
