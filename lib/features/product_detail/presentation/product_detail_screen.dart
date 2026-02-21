import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/utils/image_proxy.dart';
import '../../../shared/widgets/chamelo_image.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen>
    with SingleTickerProviderStateMixin {
  int _selectedColorIndex = 0;
  int _quantity = 1;
  late AnimationController _addController;
  late Animation<double> _addScaleAnim;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _addController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _addScaleAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.92,
        ).chain(CurveTween(curve: Curves.easeIn)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.92,
          end: 1.05,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.05,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.elasticOut)),
        weight: 30,
      ),
    ]).animate(_addController);
  }

  @override
  void dispose() {
    _addController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final product = products.firstWhere(
      (p) => p.id == widget.productId,
      orElse: () => products.first,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ─── Hero Image App Bar ───
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface.withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: () {
                  ref.read(cartProvider.notifier).addItem(product);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.accent,
                      content: Text(
                        'Added to cart',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.shopping_bag_outlined,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'product-image-${product.id}',
                child: CChameloImage(
                  url: proxyImage(product.imageUrl, width: 800),
                  fallbackText: product.name,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // ─── Product Info ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category + Name
                  Text(
                    product.category.toUpperCase(),
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.accent,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(product.name, style: AppTypography.displaySmall),
                  const SizedBox(height: 12),

                  // Price Row
                  Row(
                    children: [
                      Text(
                        '\$${product.price.toStringAsFixed(0)}',
                        style: AppTypography.priceLarge,
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          'FREE SHIPPING',
                          style: AppTypography.labelSmall.copyWith(fontSize: 9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  Text(
                    product.description ?? '',
                    style: AppTypography.bodyMedium.copyWith(height: 1.7),
                  ),
                  const SizedBox(height: 24),

                  // Color Selection
                  if (product.colors.isNotEmpty) ...[
                    Text(
                      'COLOR',
                      style: AppTypography.labelSmall.copyWith(
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      children: List.generate(product.colors.length, (i) {
                        final isSelected = i == _selectedColorIndex;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColorIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.textPrimary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.textPrimary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              product.colors[i],
                              style: AppTypography.bodySmall.copyWith(
                                color: isSelected
                                    ? AppColors.background
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Features
                  if (product.features.isNotEmpty) ...[
                    Text(
                      'FEATURES',
                      style: AppTypography.labelSmall.copyWith(
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...product.features.map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 4,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            Expanded(
                              child: Text(f, style: AppTypography.bodySmall),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Qty Selector
                  Row(
                    children: [
                      Text(
                        'QUANTITY',
                        style: AppTypography.labelSmall.copyWith(
                          letterSpacing: 2,
                        ),
                      ),
                      const Spacer(),
                      _QtyButton(
                        icon: Icons.remove,
                        onTap: () => setState(
                          () => _quantity = (_quantity - 1).clamp(1, 99),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text('$_quantity', style: AppTypography.titleMedium),
                      const SizedBox(width: 16),
                      _QtyButton(
                        icon: Icons.add,
                        onTap: () => setState(() => _quantity++),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),

      // ─── Add to Cart Button ───
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: AnimatedBuilder(
            animation: _addScaleAnim,
            builder: (context, child) =>
                Transform.scale(scale: _addScaleAnim.value, child: child),
            child: GestureDetector(
              onTap: () async {
                setState(() => _isAdding = true);
                _addController.forward(from: 0);
                for (int i = 0; i < _quantity; i++) {
                  ref.read(cartProvider.notifier).addItem(product);
                }
                await Future.delayed(const Duration(milliseconds: 600));
                if (mounted) setState(() => _isAdding = false);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.accent,
                      content: Text(
                        '${product.name} x$_quantity added to cart ✓',
                        style: AppTypography.bodySmall.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 52,
                color: _isAdding ? AppColors.accent : AppColors.textPrimary,
                child: Center(
                  child: _isAdding
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'ADD TO CART — \$${(product.price * _quantity).toStringAsFixed(0)}',
                          style: AppTypography.buttonLabel.copyWith(
                            color: AppColors.background,
                            letterSpacing: 1.5,
                          ),
                        ),
                ),
              ),
            ),
          ),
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
        width: 32,
        height: 32,
        decoration: BoxDecoration(border: Border.all(color: AppColors.border)),
        child: Icon(icon, size: 16, color: AppColors.textPrimary),
      ),
    );
  }
}
