import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:retail_app/domain/entities/product.dart';
import 'package:retail_app/presentation/viewmodels/cart_viewmodel.dart';
import 'package:retail_app/core/constants/app_constants.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool showAddToCartButton;
  final bool compact;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.showAddToCartButton = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _CompactProductCard(
        product: product,
        onTap: onTap,
        showAddToCartButton: showAddToCartButton,
      );
    }
    return _FullProductCard(
      product: product,
      onTap: onTap,
      showAddToCartButton: showAddToCartButton,
    );
  }
}

String formatCategory(String raw) {
  if (raw.isEmpty) return raw;
  final text = raw.replaceAll('-', ' ');
  return text[0].toUpperCase() + text.substring(1);
}

const _cardShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(UiConstants.cardRadius)),
  side: BorderSide(color: UiConstants.borderColor),
);

class _FullProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool showAddToCartButton;

  const _FullProductCard({
    required this.product,
    required this.onTap,
    required this.showAddToCartButton,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: UiConstants.surfaceColor,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 14),
      shape: _cardShape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 1.2,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _ProductImage(imageUrl: product.imageUrl),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: ProductPill(
                      label: formatCategory(product.category),
                      background: UiConstants.overlayPillColor,
                      foreground: UiConstants.onSurfaceColor,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      color: UiConstants.onSurfaceColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: UiConstants.ratingColor,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: UiConstants.onSurfaceColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _StockLabel(stock: product.stock),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: textTheme.titleLarge?.copyWith(
                          color: UiConstants.primaryColor,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                      if (showAddToCartButton)
                        _AddToCartButton(product: product),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final bool showAddToCartButton;

  const _CompactProductCard({
    required this.product,
    required this.onTap,
    required this.showAddToCartButton,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: UiConstants.surfaceColor,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.only(bottom: 10),
      shape: _cardShape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 88,
          child: Row(
            children: [
              SizedBox(
                width: 88,
                child: _ProductImage(imageUrl: product.imageUrl),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        product.name,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: UiConstants.onSurfaceColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: textTheme.bodyMedium?.copyWith(
                          color: UiConstants.primaryColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showAddToCartButton)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _AddToCartButton(product: product, compact: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductPill extends StatelessWidget {
  final String label;
  final Color background;
  final Color foreground;

  const ProductPill({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class _StockLabel extends StatelessWidget {
  final int stock;

  const _StockLabel({required this.stock});

  @override
  Widget build(BuildContext context) {
    if (stock > 50) return const SizedBox.shrink();

    final soldOut = stock <= 0;
    return Text(
      soldOut ? 'Agotado' : 'Pocos disponibles',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: soldOut ? UiConstants.errorColor : UiConstants.warningColor,
      ),
    );
  }
}

// Placeholder estático y fades cortos: un spinner por imagen mantiene un ticker
// activo y los fades por defecto (500/1000 ms) pintan dos capas durante el scroll.
class _ProductImage extends StatelessWidget {
  final String imageUrl;

  const _ProductImage({required this.imageUrl});

  static const Color _placeholderColor = UiConstants.placeholderColor;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: PerformanceConstants.defaultImageBoxFit,
      filterQuality: PerformanceConstants.defaultImageFilterQuality,
      memCacheWidth: PerformanceConstants.minImageCacheWidth.toInt(),
      memCacheHeight: PerformanceConstants.minImageCacheHeight.toInt(),
      fadeInDuration: const Duration(milliseconds: 120),
      fadeOutDuration: Duration.zero,
      placeholder: (context, url) => const ColoredBox(color: _placeholderColor),
      errorWidget: (context, url, error) => const ColoredBox(
        color: _placeholderColor,
        child: Icon(
          Icons.image_not_supported_outlined,
          size: UiConstants.defaultIconSize,
          color: UiConstants.mutedColor,
        ),
      ),
    );
  }
}

// Selector por producto: un cambio en el carrito reconstruye solo la card afectada.
class _AddToCartButton extends StatelessWidget {
  final Product product;
  final bool compact;

  const _AddToCartButton({required this.product, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Selector<CartViewModel, int>(
      selector: (_, cart) => cart.getQuantityForProduct(product.id),
      builder: (context, quantity, _) {
        final cartViewModel = context.read<CartViewModel>();
        final inCart = quantity > 0;

        if (inCart && !compact) {
          return DecoratedBox(
            decoration: const BoxDecoration(
              color: UiConstants.primarySoft,
              borderRadius: BorderRadius.all(Radius.circular(999)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove_rounded, size: 18),
                  color: UiConstants.primaryColor,
                  onPressed: () async {
                    if (quantity > 1) {
                      await cartViewModel.updateQuantity(
                          product.id, quantity - 1);
                    } else {
                      await cartViewModel.removeFromCart(product.id);
                    }
                  },
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: UiConstants.primaryColor,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_rounded, size: 18),
                  color: UiConstants.primaryColor,
                  onPressed: () async {
                    await cartViewModel.addToCart(
                      product.id,
                      product.name,
                      product.price,
                    );
                  },
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                ),
              ],
            ),
          );
        }

        return IconButton.filled(
          style: IconButton.styleFrom(
            backgroundColor:
                inCart ? UiConstants.primarySoft : UiConstants.primaryColor,
            foregroundColor:
                inCart ? UiConstants.primaryColor : UiConstants.onPrimaryColor,
            disabledBackgroundColor: UiConstants.borderColor,
            disabledForegroundColor: UiConstants.mutedColor,
          ),
          icon: Icon(
            inCart
                ? Icons.shopping_cart_rounded
                : Icons.add_shopping_cart_rounded,
            size: 20,
          ),
          onPressed: product.isInStock
              ? () async {
                  await cartViewModel.addToCart(
                    product.id,
                    product.name,
                    product.price,
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${product.name} agregado al carrito'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                }
              : null,
          tooltip: product.isInStock ? 'Agregar al carrito' : 'Sin stock',
        );
      },
    );
  }
}
