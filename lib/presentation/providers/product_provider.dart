import 'package:flutter/foundation.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products.dart';

class ProductProvider extends ChangeNotifier {
  final GetProducts _getProducts;
  final SearchProducts _searchProducts;
  // ignore: unused_field
  final GetProductsByCategory _getProductsByCategory;

  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  bool _isLoading = false;
  String _error = '';
  String _selectedCategory = 'All';
  String _searchQuery = '';

  // Favorites
  final Set<int> _favoriteIds = {};
  
  // Cart: productId -> quantity
  final Map<int, int> _cartItems = {};

  ProductProvider({
    required GetProducts getProducts,
    required SearchProducts searchProducts,
    required GetProductsByCategory getProductsByCategory,
  })  : _getProducts = getProducts,
        _searchProducts = searchProducts,
        _getProductsByCategory = getProductsByCategory;

  // Getters
  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _products;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  Set<int> get favoriteIds => _favoriteIds;
  Map<int, int> get cartItems => _cartItems;

  List<Product> get favoriteProducts =>
      _products.where((p) => _favoriteIds.contains(p.id)).toList();

  List<MapEntry<Product, int>> get cartProductEntries {
    final entries = <MapEntry<Product, int>>[];
    for (final entry in _cartItems.entries) {
      final matches = _products.where((p) => p.id == entry.key);
      if (matches.isNotEmpty) {
        entries.add(MapEntry(matches.first, entry.value));
      }
    }
    return entries;
  }

  int get cartItemCount => _cartItems.values.fold(0, (sum, qty) => sum + qty);

  double get cartSubtotal {
    double total = 0;
    for (final entry in _cartItems.entries) {
      final matches = _products.where((p) => p.id == entry.key);
      if (matches.isNotEmpty) {
        total += matches.first.price * entry.value;
      }
    }
    return total;
  }

  double get cartTax => cartSubtotal * 0.08;
  double get cartTotal => cartSubtotal + cartTax;

  // Actions
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _products = await _getProducts();
      _filteredProducts = List.from(_products);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> searchProductsList(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredProducts = List.from(_products);
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _filteredProducts = await _searchProducts(query);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _filteredProducts = _products
          .where((p) => p.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    if (category == 'All') {
      _filteredProducts = List.from(_products);
    } else {
      _filteredProducts = _products
          .where((p) => p.category.toLowerCase() == category.toLowerCase())
          .toList();
    }
    notifyListeners();
  }

  void toggleFavorite(int productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  void addToCart(int productId) {
    _cartItems[productId] = (_cartItems[productId] ?? 0) + 1;
    notifyListeners();
  }

  void removeFromCart(int productId) {
    _cartItems.remove(productId);
    notifyListeners();
  }

  void incrementCartItem(int productId) {
    _cartItems[productId] = (_cartItems[productId] ?? 0) + 1;
    notifyListeners();
  }

  void decrementCartItem(int productId) {
    if (_cartItems.containsKey(productId)) {
      if (_cartItems[productId]! > 1) {
        _cartItems[productId] = _cartItems[productId]! - 1;
      } else {
        _cartItems.remove(productId);
      }
      notifyListeners();
    }
  }

  Product? getProductById(int id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}
