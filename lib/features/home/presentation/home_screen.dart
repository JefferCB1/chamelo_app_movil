import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:animate_do/animate_do.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/utils/image_proxy.dart';
import '../../../shared/widgets/chamelo_image.dart';
import '../data/models/product_model.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bestsellers = ref.watch(bestsellersProvider);
    final products = ref.watch(productsProvider);
    final cartCount = ref.watch(cartItemCountProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // ─── Sticky Header ───
          SliverAppBar(
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.background,
            title: FadeInDown(
              child: Text('CHAMELO', style: AppTypography.announcementBar),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: AppColors.textPrimary),
                onPressed: () => context.push('/search'),
              ),
              Stack(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.shopping_bag_outlined,
                      color: AppColors.textPrimary,
                    ),
                    onPressed: () => context.push('/cart'),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedScale(
                        scale: cartCount > 0 ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.elasticOut,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '$cartCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),

          // ─── Announcement Bar ───
          SliverToBoxAdapter(
            child: FadeInDown(
              delay: const Duration(milliseconds: 100),
              child: Container(
                height: 36,
                color: AppColors.accent,
                child: Center(
                  child: Text(
                    '✦  FREE SHIPPING ON ORDERS OVER \$100  ✦',
                    style: AppTypography.announcementBar.copyWith(fontSize: 11),
                  ),
                ),
              ),
            ),
          ),

          // ─── Hero Section ───
          SliverToBoxAdapter(
            child: _HeroSection(
              featured: products.isNotEmpty ? products[0] : null,
            ),
          ),

          // ─── Section: Bestsellers ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
              child: FadeInLeft(
                delay: const Duration(milliseconds: 200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BESTSELLERS',
                      style: AppTypography.labelSmall.copyWith(
                        letterSpacing: 4,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Top Picks', style: AppTypography.headlineLarge),
                  ],
                ),
              ),
            ),
          ),

          // ─── Horizontal Bestseller Cards ───
          SliverToBoxAdapter(
            child: SizedBox(
              height: 300,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: bestsellers.length,
                itemBuilder: (context, index) {
                  return FadeInRight(
                    delay: Duration(milliseconds: 100 * index),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: _HorizontalProductCard(
                        product: bestsellers[index],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // ─── Section: All Products ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
              child: FadeInLeft(
                delay: const Duration(milliseconds: 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COLLECTION',
                      style: AppTypography.labelSmall.copyWith(
                        letterSpacing: 4,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('All Products', style: AppTypography.headlineLarge),
                  ],
                ),
              ),
            ),
          ),

          // ─── Products Grid ───
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 24,
                crossAxisSpacing: 16,
                childAspectRatio: 0.6,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => FadeInUp(
                  delay: Duration(milliseconds: 80 * index),
                  child: _ProductCard(product: products[index]),
                ),
                childCount: products.length,
              ),
            ),
          ),

          // ─── Why Chamelo ───
          SliverToBoxAdapter(child: _WhyChameloSection()),

          // ─── Footer ───
          SliverToBoxAdapter(child: _Footer()),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HERO SECTION
// ─────────────────────────────────────────────────────────────
class _HeroSection extends StatefulWidget {
  final ProductModel? featured;
  const _HeroSection({this.featured});

  @override
  State<_HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<_HeroSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.featured == null) return const SizedBox.shrink();
    return GestureDetector(
      onTap: () => context.push('/product/${widget.featured!.id}'),
      child: SizedBox(
        height: 480,
        child: Stack(
          children: [
            // Background Image with Hero
            Hero(
              tag: 'product-image-${widget.featured!.id}',
              child: CChameloImage(
                url: proxyImage(widget.featured!.imageUrl, width: 1200),
                fallbackText: widget.featured!.name,
                width: double.infinity,
                height: 480,
                fit: BoxFit.cover,
              ),
            ),
            // Gradient overlay
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Color(0xCC000000)],
                  stops: [0.4, 1.0],
                ),
              ),
            ),
            // Text overlay
            Positioned(
              bottom: 32,
              left: 24,
              right: 24,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.featured!.category.toUpperCase(),
                        style: AppTypography.labelSmall.copyWith(
                          color: AppColors.accent,
                          letterSpacing: 3,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.featured!.name,
                        style: AppTypography.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${widget.featured!.price.toStringAsFixed(0)}',
                        style: AppTypography.priceLarge.copyWith(fontSize: 20),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            color: Colors.white,
                            child: Text(
                              'SHOP NOW',
                              style: AppTypography.buttonLabel.copyWith(
                                color: Colors.black,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HORIZONTAL PRODUCT CARD (Bestsellers)
// ─────────────────────────────────────────────────────────────
class _HorizontalProductCard extends ConsumerStatefulWidget {
  final ProductModel product;
  const _HorizontalProductCard({required this.product});

  @override
  ConsumerState<_HorizontalProductCard> createState() =>
      _HorizontalProductCardState();
}

class _HorizontalProductCardState
    extends ConsumerState<_HorizontalProductCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () => context.push('/product/${widget.product.id}'),
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : (_isHovered ? 1.02 : 1.0),
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: SizedBox(
            width: 180,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image with Hero
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: Hero(
                      tag: 'product-horizontal-${widget.product.id}',
                      child: CChameloImage(
                        url: proxyImage(widget.product.imageUrl, width: 400),
                        fallbackText: widget.product.name,
                        fit: BoxFit.cover,
                        width: 180,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.product.name,
                  style: AppTypography.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '\$${widget.product.price.toStringAsFixed(0)}',
                      style: AppTypography.priceSmall,
                    ),
                    GestureDetector(
                      onTap: () {
                        ref.read(cartProvider.notifier).addItem(widget.product);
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
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _isHovered
                              ? AppColors.textPrimary
                              : Colors.transparent,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(
                          Icons.add,
                          size: 14,
                          color: _isHovered
                              ? AppColors.background
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// GRID PRODUCT CARD
// ─────────────────────────────────────────────────────────────
class _ProductCard extends ConsumerStatefulWidget {
  final ProductModel product;
  const _ProductCard({required this.product});

  @override
  ConsumerState<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends ConsumerState<_ProductCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: () => context.push('/product/${p.id}'),
        child: AnimatedScale(
          scale: _isPressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Image ──
              Expanded(
                child: Stack(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: double.infinity,
                      child: Hero(
                        tag: 'product-grid-${p.id}',
                        child: CChameloImage(
                          url: proxyImage(p.imageUrl, width: 500),
                          fallbackText: p.name,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    // Hover overlay
                    AnimatedOpacity(
                      opacity: _isHovered ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Container(
                        color: Colors.black.withOpacity(0.3),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            color: Colors.white,
                            child: Text(
                              'VIEW',
                              style: AppTypography.buttonLabel.copyWith(
                                color: Colors.black,
                                fontSize: 11,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bestseller badge
                    if (p.isBestseller)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          color: AppColors.accent,
                          child: Text(
                            'BESTSELLER',
                            style: AppTypography.labelSmall.copyWith(
                              fontSize: 9,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ── Info ──
              Text(
                p.name,
                style: AppTypography.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                p.category.toUpperCase(),
                style: AppTypography.labelSmall.copyWith(
                  fontSize: 9,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '\$${p.price.toStringAsFixed(0)}',
                    style: AppTypography.priceSmall,
                  ),
                  GestureDetector(
                    onTap: () {
                      ref.read(cartProvider.notifier).addItem(p);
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
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _isHovered
                            ? AppColors.textPrimary
                            : Colors.transparent,
                        border: Border.all(
                          color: _isHovered
                              ? AppColors.textPrimary
                              : AppColors.border,
                        ),
                      ),
                      child: Icon(
                        Icons.add,
                        size: 14,
                        color: _isHovered
                            ? AppColors.background
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// WHY CHAMELO SECTION
// ─────────────────────────────────────────────────────────────
class _WhyChameloSection extends StatelessWidget {
  final _features = const [
    (
      'assets/images/feature_smart_audio.png',
      'Smart Audio',
      'Built-in open-ear speakers for immersive sound',
    ),
    (
      'assets/images/feature_ai_enhanced.png',
      'AI Enhanced',
      'Real-time AI noise cancellation technology',
    ),
    (
      'assets/images/feature_all_day_style.png',
      'All-Day Style',
      'Premium materials. Designed for all occasions',
    ),
    (
      'assets/images/feature_battery.png',
      '30hr Battery',
      'Exceptional battery life, always connected',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInLeft(
            child: Text(
              'WHY CHAMELO',
              style: AppTypography.labelSmall.copyWith(
                letterSpacing: 4,
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FadeInLeft(
            delay: const Duration(milliseconds: 100),
            child: Text('Built Different', style: AppTypography.headlineLarge),
          ),
          const SizedBox(height: 28),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
            ),
            itemCount: _features.length,
            itemBuilder: (context, index) {
              final (icon, title, desc) = _features[index];
              return FadeInUp(
                delay: Duration(milliseconds: 80 * index),
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    image: DecorationImage(
                      image: AssetImage(icon),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.5),
                        BlendMode.darken,
                      ),
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Gradient overlay for better text legibility
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.8),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Spacer(),
                            Text(title, style: AppTypography.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              desc,
                              style: AppTypography.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// FOOTER
// ─────────────────────────────────────────────────────────────
class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CHAMELO',
            style: AppTypography.headlineLarge.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 8),
          Text(
            'Smart Eyewear. Redefined.',
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: AppColors.border),
          const SizedBox(height: 16),
          Text(
            '© 2025 Chamelo. All rights reserved.',
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}
