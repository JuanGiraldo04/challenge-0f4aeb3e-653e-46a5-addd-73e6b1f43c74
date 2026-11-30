import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/product.dart';
import '../viewmodels/cart_viewmodel.dart';
import '../widgets/optimized_image.dart';
import '../widgets/product_card.dart' show ProductPill, formatCategory;
import '../../core/constants/app_constants.dart';
import '../../core/utils/performance_monitor.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  final PerformanceMonitor _performanceMonitor = PerformanceMonitor();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performanceMonitor.recordWidgetBuildTime(
          'ProductDetailScreen', Duration.zero);
    });
  }

  void _incrementQuantity() {
    if (_quantity < widget.product.stock) {
      setState(() {
        _quantity++;
      });
    }
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  Future<void> _addToCart() async {
    final cartViewModel = context.read<CartViewModel>();

    try {
      await cartViewModel.addToCart(
        widget.product.id,
        widget.product.name,
        widget.product.price,
        quantity: _quantity,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.product.name} añadido al carrito'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al añadir al carrito: $e'),
            backgroundColor: UiConstants.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final imageHeight = screenWidth * 0.7;
    final product = widget.product;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: UiConstants.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: imageHeight,
            pinned: true,
            leadingWidth: 60,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: _RoundIconButton(
                icon: Icons.arrow_back_ios_new_rounded,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product_image_${product.id}',
                child: OptimizedImage(
                  imageUrl: (product.metadata?['fullImageUrl'] as String?) ??
                      product.imageUrl,
                  width: screenWidth,
                  height: imageHeight,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            actions: [
              _RoundIconButton(
                icon: Icons.ios_share_rounded,
                onPressed: () {
                  // Implementar compartir
                },
              ),
              const SizedBox(width: 8),
              _RoundIconButton(
                icon: Icons.favorite_border_rounded,
                onPressed: () {
                  // Implementar favorito
                },
              ),
              const SizedBox(width: 12),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList.list(
              children: [
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          ProductPill(
                            label: formatCategory(product.category),
                            background: UiConstants.primarySoft,
                            foreground: UiConstants.primaryColor,
                          ),
                          _AvailabilityPill(stock: product.stock),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        product.name,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                          letterSpacing: -0.4,
                          color: UiConstants.onSurfaceColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 20,
                            color: UiConstants.ratingColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.rating.toStringAsFixed(1),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: UiConstants.onSurfaceColor,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '\$${product.price.toStringAsFixed(2)}',
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              color: UiConstants.primaryColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Descripción',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: UiConstants.onSurfaceColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: textTheme.bodyMedium?.copyWith(
                          height: 1.55,
                          color: UiConstants.mutedColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _Panel(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Cantidad',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: UiConstants.onSurfaceColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Disponibles: ${product.stock}',
                              style: textTheme.bodySmall?.copyWith(
                                color: UiConstants.mutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _QuantityStepper(
                        quantity: _quantity,
                        onDecrement: _quantity > 1 ? _decrementQuantity : null,
                        onIncrement: _quantity < product.stock
                            ? _incrementQuantity
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: UiConstants.surfaceColor,
          border: Border(top: BorderSide(color: UiConstants.borderColor)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total',
                      style: textTheme.bodySmall?.copyWith(
                        color: UiConstants.mutedColor,
                      ),
                    ),
                    Text(
                      '\$${(product.price * _quantity).toStringAsFixed(2)}',
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        color: UiConstants.onSurfaceColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: product.isInStock ? _addToCart : null,
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: Text(
                      product.isInStock ? 'Añadir al carrito' : 'Sin stock',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: UiConstants.surfaceColor,
        borderRadius: BorderRadius.all(Radius.circular(UiConstants.cardRadius)),
        border: Border.fromBorderSide(
          BorderSide(color: UiConstants.borderColor),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: child,
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _RoundIconButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton.filled(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        style: IconButton.styleFrom(
          backgroundColor: UiConstants.overlayPillColor,
          foregroundColor: UiConstants.onSurfaceColor,
          fixedSize: const Size(40, 40),
        ),
      ),
    );
  }
}

class _AvailabilityPill extends StatelessWidget {
  final int stock;

  const _AvailabilityPill({required this.stock});

  @override
  Widget build(BuildContext context) {
    if (stock <= 0) {
      return const ProductPill(
        label: 'Sin stock',
        background: UiConstants.errorSoft,
        foreground: UiConstants.errorColor,
      );
    }
    if (stock <= 50) {
      return const ProductPill(
        label: 'Pocos disponibles',
        background: UiConstants.warningSoft,
        foreground: UiConstants.warningColor,
      );
    }
    return const ProductPill(
      label: 'En stock',
      background: UiConstants.successSoft,
      foreground: UiConstants.successColor,
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  const _QuantityStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: UiConstants.primarySoft,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_rounded),
            color: UiConstants.primaryColor,
            disabledColor: UiConstants.mutedColor,
            onPressed: onDecrement,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: UiConstants.primaryColor,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_rounded),
            color: UiConstants.primaryColor,
            disabledColor: UiConstants.mutedColor,
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}
