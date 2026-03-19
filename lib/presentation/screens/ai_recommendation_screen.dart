import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../theme/app_theme.dart';

class AiRecommendationScreen extends StatefulWidget {
  const AiRecommendationScreen({super.key});

  @override
  State<AiRecommendationScreen> createState() => _AiRecommendationScreenState();
}

class _AiRecommendationScreenState extends State<AiRecommendationScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = false;
  List<_Recommendation> _recommendations = [];
  String _error = '';
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _generateRecommendations() async {
    final provider = context.read<ProductProvider>();
    final favorites = provider.favoriteProducts;
    final cartProducts = provider.cartProductEntries.map((e) => e.key).toList();
    final allProducts = provider.allProducts;

    setState(() {
      _isLoading = true;
      _error = '';
      _recommendations = [];
    });

    try {
      // Smart recommendation algorithm based on user behavior
      final recommendations = _computeRecommendations(
        favorites: favorites,
        cartItems: cartProducts,
        allProducts: allProducts,
      );

      // Simulate AI processing delay for effect
      await Future.delayed(const Duration(milliseconds: 800));

      setState(() {
        _recommendations = recommendations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  List<_Recommendation> _computeRecommendations({
    required List<Product> favorites,
    required List<Product> cartItems,
    required List<Product> allProducts,
  }) {
    final interactedIds = <int>{
      ...favorites.map((p) => p.id),
      ...cartItems.map((p) => p.id),
    };

    final interactedProducts = [...favorites, ...cartItems];

    if (interactedProducts.isEmpty) {
      // Cold start: recommend highest rated products
      final sorted = List<Product>.from(allProducts)
        ..sort((a, b) => b.rating.compareTo(a.rating));
      return sorted.take(5).map((p) => _Recommendation(
        product: p,
        reason: '⭐ Top rated product with ${p.rating} stars',
        score: p.rating / 5.0,
        tag: 'Trending',
      )).toList();
    }

    // Compute category affinity scores
    final categoryScores = <String, double>{};
    for (final p in interactedProducts) {
      categoryScores[p.category] = (categoryScores[p.category] ?? 0) + 1;
    }
    
    // Compute average price preference
    double avgPrice = interactedProducts.map((p) => p.price).reduce((a, b) => a + b) / interactedProducts.length;
    double priceRange = avgPrice * 0.5;

    // Score each non-interacted product
    final candidates = allProducts.where((p) => !interactedIds.contains(p.id)).toList();
    
    final scored = candidates.map((product) {
      double score = 0;
      String reason = '';
      String tag = '';

      // Category affinity (40% weight)
      final catScore = categoryScores[product.category] ?? 0;
      final maxCatScore = categoryScores.values.isEmpty ? 1.0 : categoryScores.values.reduce((a, b) => a > b ? a : b);
      score += (catScore / maxCatScore) * 0.4;
      
      if (catScore > 0) {
        reason = '🎯 Matches your interest in ${product.category}';
        tag = 'For You';
      }

      // Price similarity (30% weight)
      final priceDiff = (product.price - avgPrice).abs();
      final priceScore = priceDiff < priceRange ? (1 - priceDiff / priceRange) : 0.0;
      score += priceScore * 0.3;
      
      if (priceScore > 0.7 && reason.isEmpty) {
        reason = '💰 Within your preferred price range';
        tag = 'Good Value';
      }

      // Rating boost (20% weight)
      score += (product.rating / 5.0) * 0.2;

      // Discount boost (10% weight)
      score += (product.discountPercentage / 100) * 0.1;
      if (product.discountPercentage > 15 && reason.isEmpty) {
        reason = '🔥 ${product.discountPercentage.toStringAsFixed(0)}% off - Great deal!';
        tag = 'Deal';
      }

      if (reason.isEmpty) {
        reason = '✨ Recommended based on your activity';
        tag = 'Suggested';
      }

      return _Recommendation(
        product: product,
        reason: reason,
        score: score,
        tag: tag,
      );
    }).toList();

    scored.sort((a, b) => b.score.compareTo(a.score));
    return scored.take(6).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_rounded, color: AppTheme.textSecondary, size: 22),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'AI Recommendations',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceDark,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.auto_awesome, color: AppTheme.amber, size: 22),
                  ),
                ],
              ),
            ),

            // AI description card
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary.withValues(alpha: 0.2),
                      AppTheme.primary.withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.primary.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.psychology_rounded, color: AppTheme.primary, size: 24),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Smart Product Advisor',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Our AI analyzes your favorites and cart items to understand your preferences — categories, price range, and style — then recommends products you\'ll love.',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _generateRecommendations,
                        icon: _isLoading
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white.withValues(alpha: 0.7),
                                ),
                              )
                            : const Icon(Icons.auto_awesome, size: 18),
                        label: Text(
                          _isLoading ? 'Analyzing...' : 'Get Recommendations',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Results
            Expanded(
              child: _isLoading
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedBuilder(
                            animation: _animController,
                            builder: (context, child) {
                              return Transform.rotate(
                                angle: _animController.value * 6.28,
                                child: child,
                              );
                            },
                            child: const Icon(Icons.auto_awesome, color: AppTheme.primary, size: 48),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Analyzing your preferences...',
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
                          ),
                        ],
                      ),
                    )
                  : _error.isNotEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline, color: AppTheme.red, size: 48),
                              const SizedBox(height: 12),
                              Text(_error, style: const TextStyle(color: AppTheme.textSecondary)),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _generateRecommendations,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : _recommendations.isEmpty
                          ? const Center(
                              child: Text(
                                'Tap the button above to get personalized recommendations!',
                                style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              itemCount: _recommendations.length,
                              separatorBuilder: (c, i) => const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final rec = _recommendations[index];
                                return _RecommendationCard(
                                  recommendation: rec,
                                  onAddToCart: () {
                                    context.read<ProductProvider>().addToCart(rec.product.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('${rec.product.title} added to cart'),
                                        backgroundColor: AppTheme.primary,
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Recommendation {
  final Product product;
  final String reason;
  final double score;
  final String tag;

  _Recommendation({
    required this.product,
    required this.reason,
    required this.score,
    required this.tag,
  });
}

class _RecommendationCard extends StatelessWidget {
  final _Recommendation recommendation;
  final VoidCallback onAddToCart;

  const _RecommendationCard({
    required this.recommendation,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final product = recommendation.product;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderDark),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  product.thumbnail,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  errorBuilder: (_, e, st) => Container(
                    width: 70,
                    height: 70,
                    color: AppTheme.surfaceDark,
                    child: const Icon(Icons.image, color: AppTheme.textSecondary),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            recommendation.tag,
                            style: const TextStyle(
                              color: AppTheme.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(recommendation.score * 100).toInt()}% match',
                          style: TextStyle(
                            color: AppTheme.textSecondary.withValues(alpha: 0.7),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '\$${product.price.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded, color: AppTheme.amber, size: 14),
                        const SizedBox(width: 2),
                        Text(
                          product.rating.toStringAsFixed(1),
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onAddToCart,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add_shopping_cart, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            recommendation.reason,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
