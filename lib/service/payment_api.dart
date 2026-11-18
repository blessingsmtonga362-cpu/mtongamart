import '../core/network/api_client.dart';

class OrderReceipt {
  final String id;

  const OrderReceipt({required this.id});

  factory OrderReceipt.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId == null) throw const FormatException('Order response has no id.');
    return OrderReceipt(id: rawId.toString());
  }
}

class PaymentReceipt {
  final String id;
  final String status;

  const PaymentReceipt({required this.id, required this.status});

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    if (rawId == null) {
      throw const FormatException('Payment response has no id.');
    }
    return PaymentReceipt(
      id: rawId.toString(),
      status: json['status']?.toString() ?? 'PENDING',
    );
  }
}

class PaymentApi {
  final ApiClient _apiClient;

  PaymentApi({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Future<OrderReceipt> createOrder({required String deliveryMethod}) async {
    final response = await _apiClient.post(
      '/orders',
      body: {'deliveryMethod': deliveryMethod},
      requiresAuth: true,
    );
    return OrderReceipt.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<PaymentReceipt> initializePayment({
    required String orderId,
    required String operator,
    required String mobile,
  }) async {
    final response = await _apiClient.post(
      '/payments/initialize',
      body: {'orderId': orderId, 'operator': operator, 'mobile': mobile},
      requiresAuth: true,
    );
    return PaymentReceipt.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<PaymentReceipt> getPaymentStatus(String paymentId) async {
    final response = await _apiClient.get(
      '/payments/$paymentId/status',
      requiresAuth: true,
    );
    return PaymentReceipt.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<PaymentReceipt> getOrderPaymentStatus(String orderId) async {
    final response = await _apiClient.get(
      '/payments/orders/$orderId/status',
      requiresAuth: true,
    );
    return PaymentReceipt.fromJson(Map<String, dynamic>.from(response as Map));
  }
}
