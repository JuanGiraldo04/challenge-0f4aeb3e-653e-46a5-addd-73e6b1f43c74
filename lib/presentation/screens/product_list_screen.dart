import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/product.dart';
import '../viewmodels/product_viewmodel.dart';
import '../widgets/product_card.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/performance_monitor.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final ScrollController _scrollController = ScrollController();
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performanceMonitor.startMonitoring();
      _onRefresh();
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final viewModel = context.read<ProductViewModel>();
      if (!viewModel.isLoading && viewModel.hasMoreProducts) {
        viewModel.loadMoreProducts();
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _performanceMonitor.stopMonitoring();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    final viewModel = context.read<ProductViewModel>();
    await viewModel.loadProducts(refresh: true);
  }

  void _navigateToDetail(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Descubre'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              // Implementar búsqueda
            },
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              // Implementar filtros
            },
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: Consumer<ProductViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading && viewModel.products.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: UiConstants.primaryColor,
                strokeWidth: 3,
              ),
            );
          }

          if (viewModel.errorMessage != null && viewModel.products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: UiConstants.errorSoft,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Icon(
                          Icons.cloud_off_rounded,
                          size: 40,
                          color: UiConstants.errorColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No pudimos cargar los productos',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: UiConstants.titleFontSize,
                        fontWeight: FontWeight.w700,
                        color: UiConstants.onBackgroundColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Revisa tu conexión e inténtalo de nuevo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: UiConstants.defaultFontSize,
                        color: UiConstants.mutedColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _onRefresh,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            color: UiConstants.primaryColor,
            child: ListView.builder(
              controller: _scrollController,
              cacheExtent: PerformanceConstants.listViewCacheExtent.toDouble(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              itemCount: viewModel.products.length +
                  (viewModel.hasMoreProducts ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= viewModel.products.length) {
                  return const Padding(
                    padding: EdgeInsets.all(UiConstants.defaultPadding),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final product = viewModel.products[index];
                return ProductCard(
                  product: product,
                  onTap: () => _navigateToDetail(product),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
