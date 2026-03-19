import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/domain/entities/product.dart';
import 'package:ecommerce_app/domain/usecases/get_products.dart';
import 'package:ecommerce_app/domain/repositories/product_repository.dart';
import 'package:ecommerce_app/presentation/providers/product_provider.dart';
import 'package:ecommerce_app/presentation/screens/home_screen.dart';
import 'package:ecommerce_app/presentation/theme/app_theme.dart';

// Mock repository for testing
class MockProductRepository implements ProductRepository {
  @override
  Future<List<Product>> getProducts() async {
    return [
      const Product(
        id: 1,
        title: 'Test Headphones',
        description: 'Great sound quality',
        price: 99.99,
        discountPercentage: 10.0,
        rating: 4.5,
        stock: 50,
        brand: 'TestBrand',
        category: 'audio',
        thumbnail: 'https://via.placeholder.com/150',
        images: ['https://via.placeholder.com/150'],
      ),
      const Product(
        id: 2,
        title: 'Test Watch',
        description: 'Elegant design',
        price: 199.99,
        discountPercentage: 5.0,
        rating: 4.8,
        stock: 30,
        brand: 'WatchBrand',
        category: 'watches',
        thumbnail: 'https://via.placeholder.com/150',
        images: ['https://via.placeholder.com/150'],
      ),
    ];
  }

  @override
  Future<Product> getProductById(int id) async {
    final products = await getProducts();
    return products.firstWhere((p) => p.id == id);
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    final products = await getProducts();
    return products.where((p) => p.title.toLowerCase().contains(query.toLowerCase())).toList();
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    final products = await getProducts();
    return products.where((p) => p.category == category).toList();
  }

  @override
  Future<List<String>> getCategories() async {
    return ['audio', 'watches'];
  }
}

ProductProvider createMockProvider() {
  final repo = MockProductRepository();
  return ProductProvider(
    getProducts: GetProducts(repo),
    searchProducts: SearchProducts(repo),
    getProductsByCategory: GetProductsByCategory(repo),
  );
}

Widget createTestApp({required Widget child, ProductProvider? provider}) {
  return ChangeNotifierProvider<ProductProvider>(
    create: (_) => provider ?? createMockProvider(),
    child: MaterialApp(
      theme: AppTheme.darkTheme,
      home: child,
    ),
  );
}

void main() {
  group('Home Screen Widget Tests', () {
    testWidgets('renders header with title "New Arrivals"', (tester) async {
      await tester.pumpWidget(createTestApp(child: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('New Arrivals'), findsOneWidget);
    });

    testWidgets('renders search bar', (tester) async {
      await tester.pumpWidget(createTestApp(child: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('renders category chips', (tester) async {
      await tester.pumpWidget(createTestApp(child: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('All'), findsOneWidget);
    });

    testWidgets('renders first product card after loading', (tester) async {
      await tester.pumpWidget(createTestApp(child: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      // First product should be visible (may need to check with skipOffstage)
      expect(find.text('Test Headphones', skipOffstage: false), findsOneWidget);
    });

    testWidgets('renders Add to Cart buttons', (tester) async {
      await tester.pumpWidget(createTestApp(child: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Add to Cart', skipOffstage: false), findsWidgets);
    });

    testWidgets('renders bottom navigation bar with 3 items', (tester) async {
      await tester.pumpWidget(createTestApp(child: const HomeScreen()));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('FAVORITE'), findsOneWidget);
      expect(find.text('CART'), findsOneWidget);
    });
  });

  group('Product Provider Unit Tests', () {
    test('addToCart adds product to cart', () {
      final provider = createMockProvider();
      provider.addToCart(1);
      expect(provider.cartItems.containsKey(1), true);
      expect(provider.cartItems[1], 1);
    });

    test('toggleFavorite adds and removes favorite', () {
      final provider = createMockProvider();
      provider.toggleFavorite(1);
      expect(provider.isFavorite(1), true);
      provider.toggleFavorite(1);
      expect(provider.isFavorite(1), false);
    });

    test('incrementCartItem increases quantity', () {
      final provider = createMockProvider();
      provider.addToCart(1);
      provider.incrementCartItem(1);
      expect(provider.cartItems[1], 2);
    });

    test('decrementCartItem decreases quantity', () {
      final provider = createMockProvider();
      provider.addToCart(1);
      provider.incrementCartItem(1);
      provider.decrementCartItem(1);
      expect(provider.cartItems[1], 1);
    });

    test('decrementCartItem removes item when quantity is 1', () {
      final provider = createMockProvider();
      provider.addToCart(1);
      provider.decrementCartItem(1);
      expect(provider.cartItems.containsKey(1), false);
    });

    test('loadProducts populates product list', () async {
      final provider = createMockProvider();
      await provider.loadProducts();
      expect(provider.products.length, 2);
      expect(provider.products[0].title, 'Test Headphones');
    });

    test('filterByCategory filters correctly', () async {
      final provider = createMockProvider();
      await provider.loadProducts();
      provider.filterByCategory('audio');
      expect(provider.products.length, 1);
      expect(provider.products[0].category, 'audio');
    });

    test('cartSubtotal calculates correctly', () async {
      final provider = createMockProvider();
      await provider.loadProducts();
      provider.addToCart(1); // 99.99
      provider.addToCart(1); // 99.99 again
      expect(provider.cartSubtotal, closeTo(199.98, 0.01));
    });
  });
}
