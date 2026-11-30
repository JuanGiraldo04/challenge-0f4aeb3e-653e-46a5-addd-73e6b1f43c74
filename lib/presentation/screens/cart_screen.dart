import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/cart_item.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../widgets/optimized_image.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/performance_monitor.dart';
import 'product_detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performanceMonitor.recordWidgetBuildTime('CartScreen', Duration.zero);
    });
  }

  double get _totalPrice {
    final viewModel = context.read<CartViewModel>();
    return viewModel.totalPrice;
  }

  int get _totalItems {
    final viewModel = context.read<CartViewModel>();
    return viewModel.totalItems;
  }

  Future<void> _checkout() async {
    final viewModel = context.read<CartViewModel>();

    try {
      await viewModel.clearCart();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido realizado con éxito'),
            duration: Duration(seconds: 2),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al procesar el pedido: $e'),
            backgroundColor: UiConstants.errorColor,
          ),
        );
      }
    }
  }

  void _updateQuantity(CartItem item, int newQuantity) {
    if (newQuantity <= 0) {
      _removeItem(item);
      return;
    }

    final viewModel = context.read<CartViewModel>();
    viewModel.updateQuantity(item.productId, newQuantity);
  }

  void _removeItem(CartItem item) {
    final viewModel = context.read<CartViewModel>();
    viewModel.removeFromCart(item.productId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UiConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('Mi carrito'),
        actions: [
          Consumer<CartViewModel>(
            builder: (context, viewModel, child) {
              if (viewModel.items.isNotEmpty) {
                return IconButton(
                  icon: const Icon(Icons.delete_sweep_outlined),
                  tooltip: 'Vaciar carrito',
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: UiConstants.surfaceColor,
                        surfaceTintColor: Colors.transparent,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(
                            Radius.circular(UiConstants.cardRadius),
                          ),
                        ),
                        title: const Text('Vaciar carrito'),
                        content: const Text(
                          '¿Estás seguro de que quieres eliminar todos los productos?',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancelar'),
                          ),
                          TextButton(
                            onPressed: () {
                              viewModel.clearCart();
                              Navigator.pop(context);
                            },
                            child: const Text(
                              'Eliminar',
                              style: TextStyle(color: UiConstants.errorColor),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 4),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(),
        ),
      ),
      body: Consumer<CartViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: UiConstants.primaryColor,
                strokeWidth: 3,
              ),
            );
          }

          if (viewModel.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        color: UiConstants.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(28),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          size: 48,
                          color: UiConstants.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Tu carrito está vacío',
                      style: TextStyle(
                        fontSize: UiConstants.titleFontSize + 2,
                        fontWeight: FontWeight.w800,
                        color: UiConstants.onBackgroundColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Añade productos para comenzar',
                      style: TextStyle(
                        fontSize: UiConstants.defaultFontSize + 1,
                        color: UiConstants.mutedColor,
                      ),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Continuar comprando'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(UiConstants.defaultPadding),
                  itemCount: viewModel.items.length,
                  itemBuilder: (context, index) {
                    final item = viewModel.items[index];
                    return _CartItemCard(
                      item: item,
                      onQuantityChanged: (quantity) =>
                          _updateQuantity(item, quantity),
                      onRemove: () => _removeItem(item),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ProductDetailScreen(
                              product: item.product,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: UiConstants.surfaceColor,
                  border: Border(
                    top: BorderSide(color: UiConstants.borderColor),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(UiConstants.defaultPadding),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total ($_totalItems productos)',
                              style: const TextStyle(
                                fontSize: UiConstants.defaultFontSize + 1,
                                color: UiConstants.mutedColor,
                              ),
                            ),
                            Text(
                              '\$${_totalPrice.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: UiConstants.onSurfaceColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _checkout,
                            icon: const Icon(Icons.lock_outline_rounded),
                            label: const Text('Proceder al pago'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final Function(int) onQuantityChanged;
  final VoidCallback onRemove;
  final VoidCallback onTap;

  const _CartItemCard({
    required this.item,
    required this.onQuantityChanged,
    required this.onRemove,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: UiConstants.surfaceColor,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 12),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(UiConstants.cardRadius)),
        side: BorderSide(color: UiConstants.borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: OptimizedImage(
                  imageUrl: item.product.imageUrl,
                  width: 88,
                  height: 88,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: const TextStyle(
                        fontSize: UiConstants.defaultFontSize + 1,
                        fontWeight: FontWeight.w700,
                        color: UiConstants.onSurfaceColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${item.product.price.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: UiConstants.subtitleFontSize,
                        color: UiConstants.primaryColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            color: UiConstants.primarySoft,
                            borderRadius: BorderRadius.all(
                              Radius.circular(999),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () =>
                                    onQuantityChanged(item.quantity - 1),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.remove_rounded,
                                    size: 18,
                                    color: UiConstants.primaryColor,
                                  ),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  item.quantity.toString(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: UiConstants.primaryColor,
                                  ),
                                ),
                              ),
                              InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () =>
                                    onQuantityChanged(item.quantity + 1),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 18,
                                    color: UiConstants.primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: UiConstants.errorColor,
                          ),
                          tooltip: 'Eliminar',
                          onPressed: onRemove,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
