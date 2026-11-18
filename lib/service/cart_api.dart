import '../models/cart.dart';
import '../core/network/api_client.dart';

class CartService {
  final ApiClient _apiClient;

  CartService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Future<Cart> getCart() async {
    final response = await _apiClient.get('/cart', requiresAuth: true);
    return Cart.fromJson(response as Map<String, dynamic>);
  }

  Future<void> addToCart(int productId, {int quantity = 1}) async {
    await _apiClient.post(
      '/cart',
      body: {'productId': productId, 'quantity': quantity},
      requiresAuth: true,
    );
  }

  Future<void> changeQuantity(int cartItemId, int delta) async {
    await _apiClient.patch(
      '/cart/items/$cartItemId/quantity',
      body: {'delta': delta},
      requiresAuth: true,
    );
  }

  Future<void> removeItem(int cartItemId) async {
    await _apiClient.delete(
      '/cart/items/$cartItemId',
      requiresAuth: true,
    );
  }
}
