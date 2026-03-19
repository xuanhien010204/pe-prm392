import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com';
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<ProductModel>> getProducts({int limit = 30, int skip = 0}) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/products?limit=$limit&skip=$skip'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> productsJson = data['products'];
      return productsJson.map((json) => ProductModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load products: ${response.statusCode}');
    }
  }

  Future<ProductModel> getProductById(int id) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/products/$id'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return ProductModel.fromJson(data);
    } else {
      throw Exception('Failed to load product: ${response.statusCode}');
    }
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/products/search?q=$query'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> productsJson = data['products'];
      return productsJson.map((json) => ProductModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to search products: ${response.statusCode}');
    }
  }

  Future<List<ProductModel>> getProductsByCategory(String category) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/products/category/$category'),
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> productsJson = data['products'];
      return productsJson.map((json) => ProductModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load category products: ${response.statusCode}');
    }
  }

  Future<List<String>> getCategories() async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/products/category-list'),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((e) => e.toString()).toList();
    } else {
      throw Exception('Failed to load categories: ${response.statusCode}');
    }
  }
}
