import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/domain/entities/product.dart';
import 'package:ecommerce_app/domain/usecases/get_products.dart';
import 'package:ecommerce_app/domain/repositories/product_repository.dart';
import 'package:ecommerce_app/presentation/providers/product_provider.dart';
import 'package:ecommerce_app/presentation/screens/home_screen.dart';
import 'package:ecommerce_app/presentation/screens/favorites_screen.dart';
import 'package:ecommerce_app/presentation/screens/cart_screen.dart';
import 'package:ecommerce_app/presentation/theme/app_theme.dart';

class MockProductRepository implements ProductRepository {
  @override
  Future<List<Product>> getProducts() async {
    return [
      const Product(
        id: 1,
        title: 'Nav Test Product',
        description: 'Test desc',
        price: 49.99,
        discountPercentage: 10.0,
        rating: 4.5,
        stock: 50,
        brand: 'TestBrand',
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
  Future<List<Product>> searchProducts(String query) async => await getProducts();

  @override
  Future<List<Product>> getProductsByCategory(String category) async => await getProducts();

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

Widget _createApp({required Widget home, ProductProvider? provider}) {
  return ChangeNotifierProvider<ProductProvider>(
    create: (_) => provider ?? _createProvider(),
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      home: home,
    ),
  );
}

void main() {
  group('Navigation Tests', () {
    testWidgets('tapping product card navigates to detail screen', (tester) async {
      await tester.pumpWidget(_createApp(home: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // Scroll to ensure product is visible, then tap
      final productCard = find.text('Nav Test Product', skipOffstage: false);
      expect(productCard, findsOneWidget);
      await tester.ensureVisible(productCard);
      await tester.pump();
      await tester.tap(productCard);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Detail screen should show description section
      expect(find.text('Description', skipOffstage: false), findsOneWidget);
    });

    testWidgets('bottom nav navigates to Favorites screen', (tester) async {
      await tester.pumpWidget(_createApp(home: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('FAVORITE'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Favorites'), findsOneWidget);
    });

    testWidgets('bottom nav navigates to Cart screen', (tester) async {
      await tester.pumpWidget(_createApp(home: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('CART'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Your Cart'), findsOneWidget);
    });

    testWidgets('Favorites screen shows empty state', (tester) async {
      await tester.pumpWidget(_createApp(home: const FavoritesScreen()));
      await tester.pump();

      expect(find.text('No favorites yet'), findsOneWidget);
    });

    testWidgets('Cart screen shows empty state', (tester) async {
      await tester.pumpWidget(_createApp(home: const CartScreen()));
      await tester.pump();

      expect(find.text('Your cart is empty'), findsOneWidget);
    });

    testWidgets('Favorites screen shows items when favorites exist', (tester) async {
      final provider = _createProvider();
      await provider.loadProducts();
      provider.toggleFavorite(1);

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

      expect(find.text('Nav Test Product'), findsOneWidget);
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });
  });
}
