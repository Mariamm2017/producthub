import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../models/product.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();
  List<Product> _products = [];
  bool _isLoading = false;
  int _currentPage = 1;
  int _totalPages = 1;
  String _searchQuery = '';
  String _selectedCategory = 'all';

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get hasMorePages => _currentPage < _totalPages;

  Future<void> loadProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _products.clear();
    }
    
    if (_isLoading) return;
    
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _productService.getProducts(
        page: _currentPage,
        search: _searchQuery,
        category: _selectedCategory,
      );
      
      if (refresh) {
        _products = result['products'];
      } else {
        _products.addAll(result['products']);
      }
      
      _totalPages = result['totalPages'];
    } catch (e) {
      debugPrint('Error loading products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadNextPage() async {
    if (hasMorePages && !_isLoading) {
      _currentPage++;
      await loadProducts();
    }
  }

  Future<void> refreshProducts() async {
    await loadProducts(refresh: true);
  }

  Future<void> searchProducts(String query) async {
    _searchQuery = query;
    await refreshProducts();
  }

  Future<void> filterByCategory(String category) async {
    _selectedCategory = category;
    await refreshProducts();
  }

Future<void> addProduct(Map<String, dynamic> productData) async {
  try {
    _isLoading = true;
    notifyListeners();
    
    final newProduct = await _productService.createProduct(productData);
    _products.insert(0, newProduct);
    
    // ScaffoldMessenger.of(context).showSnackBar(
    //   const SnackBar(content: Text('Product added successfully'), backgroundColor: Colors.green),
    // );
  } catch (e) {
    rethrow;
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}

Future<void> updateProduct(String id, Map<String, dynamic> productData) async {
  try {
    _isLoading = true;
    notifyListeners();
    
    final updatedProduct = await _productService.updateProduct(id, productData);
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) {
      _products[index] = updatedProduct;
    }
    
    // ScaffoldMessenger.of(context).showSnackBar(
    //   const SnackBar(content: Text('Product updated successfully'), backgroundColor: Colors.blue),
    // );
  } catch (e) {
    rethrow;
  } finally {
    _isLoading = false;
    notifyListeners();
  }
}

  Future<void> deleteProduct(String id) async {
    try {
      await _productService.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}