
import 'api_service.dart';
import '../models/product.dart';

class ProductService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? category,
  }) async {
    final queryParams = {
      'page': page.toString(),
      'limit': limit.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (category != null && category != 'all') 'category': category,
    };

    final response = await _apiService.get('/products', queryParams: queryParams);
    
    final products = (response['data']['products'] as List)
        .map((p) => Product.fromJson(p))
        .toList();
    
    return {
      'products': products,
      'totalPages': response['data']['pagination']['totalPages'],
      'total': response['data']['pagination']['total'],
    };
  }

  Future<Product> getProduct(String id) async {
    final response = await _apiService.get('/products/$id');
    return Product.fromJson(response['data']);
  }

  Future<Product> createProduct(Map<String, dynamic> data) async {
    final response = await _apiService.post('/products', data);
    return Product.fromJson(response['data']);
  }

  Future<Product> updateProduct(String id, Map<String, dynamic> data) async {
    final response = await _apiService.put('/products/$id', data);
    return Product.fromJson(response['data']);
  }

  Future<void> deleteProduct(String id) async {
    await _apiService.delete('/products/$id');
  }
}