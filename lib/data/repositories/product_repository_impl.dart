import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../services/api_service.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ApiService apiService;

  ProductRepositoryImpl({required this.apiService});

  @override
  Future<List<Product>> getProducts() async {
    return await apiService.getProducts();
  }

  @override
  Future<Product> getProductById(int id) async {
    return await apiService.getProductById(id);
  }

  @override
  Future<List<Product>> searchProducts(String query) async {
    return await apiService.searchProducts(query);
  }

  @override
  Future<List<Product>> getProductsByCategory(String category) async {
    return await apiService.getProductsByCategory(category);
  }

  @override
  Future<List<String>> getCategories() async {
    return await apiService.getCategories();
  }
}
