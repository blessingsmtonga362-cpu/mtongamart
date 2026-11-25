import 'package:mtongamart/core/network/api_client.dart';
import 'package:mtongamart/models/category.dart';
import 'package:mtongamart/models/product.dart';

class CategoryApi {
  final ApiClient _apiClient;

  CategoryApi({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Category>> getCategories() async {
    final response = await _apiClient.get('/bule', requiresAuth: false);
    if (response is! List) {
      throw const FormatException('Category response is invalid.');
    }
    return response
        .whereType<Map>()
        .map((json) => Category.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<List<Product>> getProductsByCategory(String categoryId) async {
    final response = await _apiClient.get(
      '/products/single/$categoryId',
      requiresAuth: false,
    );
    if (response is! List) {
      throw const FormatException('Product response is invalid.');
    }
    return response
        .whereType<Map>()
        .map((json) => Product.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
}

