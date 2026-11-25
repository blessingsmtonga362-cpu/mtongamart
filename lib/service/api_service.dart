import 'package:mtongamart/core/network/api_client.dart';
import 'package:mtongamart/models/product.dart';

class ProductService {
  final ApiClient _apiClient;

  ProductService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<List<Product>> getProducts() async {
    final response = await _apiClient.get('/products', requiresAuth: false);
    if (response is! List) {
      throw const FormatException('Product response is invalid.');
    }
    return response
        .whereType<Map>()
        .map((json) => Product.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
}
