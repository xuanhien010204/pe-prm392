import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/domain/entities/product.dart';
import 'package:ecommerce_app/domain/usecases/get_products.dart';
import 'package:ecommerce_app/domain/repositories/product_repository.dart';
import 'package:ecommerce_app/presentation/providers/product_provider.dart';
import 'package:ecommerce_app/presentation/screens/cart_screen.dart';
import 'package:ecommerce_app/presentation/screens/favorites_screen.dart';
import 'package:ecommerce_app/presentation/theme/app_theme.dart';

class MockProductRepository implements ProductRepository {
  @override
  Future<List<Product>> getProducts() async {
    return [
      const Product(
        id: 1,
        title: 'Integration Test Product',
        description: 'Product for integration testing',
        price: 29.99,
        discountPercentage: 5.0,
        rating: 4.2,
        stock: 100,
        brand: 'IntBrand',
        category: 'beauty',
        thumbnail: 'https://via.placeholder.com/150',
        images: ['https://via.placeholder.com/150'],
      ),
    ];
  }

  @override
  Future<Product> getProductById(int id) async {
    return (await getProducts()).firstWhere((p) => p.id == id);
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    return await getProducts();
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    return await getProducts();
  }

  @override
  Future<List<String>> getCategories() async => ['beauty'];
}

ProductProvider _createProvider() {
  final repo = MockProductRepository();
  return ProductProvider(
    getProducts: GetProducts(repo),
    searchProducts: SearchProducts(repo),
    getProductsByCategory: GetProductsByCategory(repo),
  );
}

void main() {
  group('Integration Tests – Full User Flow', () {
    testWidgets('Add to cart via provider and verify in cart screen', (tester) async {
      final provider = _createProvider();
      await provider.loadProducts();

      // Add item to cart programmatically
      provider.addToCart(1);
      expect(provider.cartItemCount, 1);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProductProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CartScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify product appears in cart
      expect(find.text('Your Cart'), findsOneWidget);
      expect(find.text('Integration Test Product'), findsOneWidget);
      expect(find.text('\$29.99'), findsWidgets);
    });

    testWidgets('Favorite flow: add favorite → verify in favorites screen → remove', (tester) async {
      final provider = _createProvider();
      await provider.loadProducts();

      // Toggle favorite
      provider.toggleFavorite(1);
      expect(provider.isFavorite(1), true);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProductProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const FavoritesScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify favorite product is shown
      expect(find.text('Integration Test Product'), findsOneWidget);

      // Remove from favorites by tapping the favorite icon
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pump();

      // Verify empty state
      expect(provider.isFavorite(1), false);
      expect(find.text('No favorites yet'), findsOneWidget);
    });

    testWidgets('Cart quantity adjustment flow', (tester) async {
      final provider = _createProvider();
      await provider.loadProducts();
      provider.addToCart(1);

      await tester.pumpWidget(
        ChangeNotifierProvider<ProductProvider>.value(
          value: provider,
          child: MaterialApp(
            theme: AppTheme.darkTheme,
            home: const CartScreen(),
          ),
        ),
      );
      await tester.pump();

      // Verify cart screen shows the product
      expect(find.text('Integration Test Product'), findsOneWidget);

      // Find and tap increment button
      final addButton = find.byIcon(Icons.add);
      expect(addButton, findsOneWidget);
      await tester.tap(addButton);
      await tester.pump();

      // Verify quantity increased
      expect(provider.cartItems[1], 2);

      // Tap decrement
      final removeButton = find.byIcon(Icons.remove);
      await tester.tap(removeButton);
      await tester.pump();

      expect(provider.cartItems[1], 1);
    });
  });
}
