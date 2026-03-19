import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'data/services/api_service.dart';
import 'data/repositories/product_repository_impl.dart';
import 'domain/usecases/get_products.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Setup dependency injection
    final apiService = ApiService();
    final productRepository = ProductRepositoryImpl(apiService: apiService);
    final getProducts = GetProducts(productRepository);
    final searchProducts = SearchProducts(productRepository);
    final getProductsByCategory = GetProductsByCategory(productRepository);

    return ChangeNotifierProvider(
      create: (_) => ProductProvider(
        getProducts: getProducts,
        searchProducts: searchProducts,
        getProductsByCategory: getProductsByCategory,
      ),
      child: MaterialApp(
        title: 'E-Commerce App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme.copyWith(
          textTheme: GoogleFonts.interTextTheme(
            ThemeData.dark().textTheme,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
