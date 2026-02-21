import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/utils/image_proxy.dart';
import '../../../shared/widgets/chamelo_image.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final subtotal = ref.watch(cartSubtotalProvider);
    final freeShippingThreshold = 200.0;
    final remainingForFreeShipping = (freeShippingThreshold - subtotal).clamp(
      0.0,
      freeShippingThreshold,
    );
    final shippingProgress = (subtotal / freeShippingThreshold).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'YOUR CART (${cartItems.length})',
          style: AppTypography.titleLarge.copyWith(letterSpacing: 2),
        ),
        centerTitle: true,
      ),
      body: cartItems.isEmpty
          ? _buildEmptyCart(context)
          : Column(
              children: [
                // ─── Free Shipping Progress ───
                FadeIn(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                remainingForFreeShipping > 0
                                    ? 'You are \$${remainingForFreeShipping.toStringAsFixed(0)} away from FREE SHIPPING!'
                                    : '🎉 You qualify for FREE SHIPPING!',
                                style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.local_shipping_outlined,
                              color: shippingProgress >= 1.0
                                  ? AppColors.success
                                  : AppColors.textTertiary,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: shippingProgress,
                            backgroundColor: AppColors.surfaceVariant,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              shippingProgress >= 1.0
                                  ? AppColors.success
                                  : AppColors.accent,
                            ),
                            minHeight: 4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ─── Cart Items ───
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: cartItems.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final item = cartItems[index];
                      return FadeInLeft(
                        delay: Duration(milliseconds: 100 * index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            children: [
                              // Product image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: CChameloImage(
                                  url: proxyImage(item.imageUrl, width: 80),
                                  fallbackText: item.name,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 14),
                              // Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: AppTypography.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${item.price.toStringAsFixed(2)}',
                                      style: AppTypography.priceSmall,
                                    ),
                                    const SizedBox(height: 10),
                                    // Quantity controls
                                    Row(
                                      children: [
                                        _QtyButton(
                                          icon: Icons.remove,
                                          onTap: () => ref
                                              .read(cartProvider.notifier)
                                              .updateQuantity(
                                                item.productId,
                                                item.quantity - 1,
                                              ),
                                        ),
                                        Container(
                                          width: 36,
                                          alignment: Alignment.center,
                                          child: Text(
                                            '${item.quantity}',
                                            style: AppTypography.titleMedium,
                                          ),
                                        ),
                                        _QtyButton(
                                          icon: Icons.add,
                                          onTap: () => ref
                                              .read(cartProvider.notifier)
                                              .updateQuantity(
                                                item.productId,
                                                item.quantity + 1,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Delete
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: AppColors.textTertiary,
                                ),
                                onPressed: () => ref
                                    .read(cartProvider.notifier)
                                    .removeItem(item.productId),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ─── Promo Code ───
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: InputDecoration(
                            hintText: 'Enter promo code',
                            hintStyle: AppTypography.bodySmall,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.accent,
                        ),
                        child: Text(
                          'APPLY',
                          style: AppTypography.labelLarge.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ─── Order Summary ───
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal', style: AppTypography.bodyMedium),
                          Text(
                            '\$${subtotal.toStringAsFixed(2)}',
                            style: AppTypography.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Shipping', style: AppTypography.bodyMedium),
                          Text(
                            subtotal >= freeShippingThreshold
                                ? 'FREE'
                                : '\$12.00',
                            style: AppTypography.bodyMedium.copyWith(
                              color: subtotal >= freeShippingThreshold
                                  ? AppColors.success
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estimated Total',
                            style: AppTypography.titleLarge,
                          ),
                          Text(
                            '\$${(subtotal + (subtotal >= freeShippingThreshold ? 0 : 12)).toStringAsFixed(2)}',
                            style: AppTypography.price,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => context.push('/checkout'),
                          child: Text(
                            'CHECKOUT →',
                            style: AppTypography.button.copyWith(
                              color: AppColors.buttonPrimaryText,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () => context.pop(),
                        child: Text(
                          'Continue Shopping',
                          style: AppTypography.bodySmall.copyWith(
                            decoration: TextDecoration.underline,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: FadeIn(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 16),
            Text('Your cart is empty', style: AppTypography.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Explore our collection and find\nyour perfect smart eyewear.',
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('SHOP NOW'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QtyButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(border: Border.all(color: AppColors.border)),
        child: Icon(icon, size: 14, color: AppColors.textPrimary),
      ),
    );
  }
}
