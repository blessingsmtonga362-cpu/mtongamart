import 'package:flutter/material.dart';
import 'models/cart.dart' as model;
import 'service/cart_api.dart';
import 'service/payment_api.dart';
import 'payment_status_screen.dart';
import 'payment_phone_validator.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/network/api_exceptions.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService cartService = CartService();
  final PaymentApi paymentApi = PaymentApi();
  final SecureStorageService secureStorage = SecureStorageService();
  model.Cart? userCart;
  bool isLoading = true;
  String? errorMessage;

  String selectedDelivery = "shop";
  String? selectedPayment;
  final TextEditingController paymentController = TextEditingController();
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    loadCart();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _resumePendingPayment(),
    );
  }

  @override
  void dispose() {
    paymentController.dispose();
    super.dispose();
  }

  Future<void> loadCart() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await cartService.getCart();
      if (!mounted) return;
      setState(() {
        userCart = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  Future<void> _changeQuantity(int itemId, int delta) async {
    try {
      await cartService.changeQuantity(itemId, delta);
      await loadCart();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update cart: $e')));
    }
  }

  Future<void> _removeItem(int itemId) async {
    try {
      await cartService.removeItem(itemId);
      await loadCart();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not remove item: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF10B981)),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.redAccent,
                size: 60,
              ),
              const SizedBox(height: 12),
              Text(
                "Failed to load cart",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: loadCart,
                icon: const Icon(Icons.refresh),
                label: const Text("Retry"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final items = userCart?.items ?? [];

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            const Text(
              "Your cart is empty",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: loadCart,
              icon: const Icon(Icons.refresh),
              label: const Text("Refresh Cart"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    double subtotal = 0;
    for (var item in items) {
      subtotal += item.product.price * item.quantity;
    }

    double delivery = selectedDelivery == "shop" ? 0 : 2000;
    double total = subtotal + delivery;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Refresh
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "My Cart",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: loadCart,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // =========================
            // ORDER SUMMARY CARD
            // =========================
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                color: Colors.white,
              ),
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Text(
                      "Order Summary",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Cart Items List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: item.product.image.startsWith('http')
                                  ? Image.network(
                                      item.product.image,
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stack) =>
                                          Container(
                                            height: 70,
                                            width: 70,
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.shopping_bag,
                                            ),
                                          ),
                                    )
                                  : Image.asset(
                                      item.product.image,
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stack) =>
                                          Container(
                                            height: 70,
                                            width: 70,
                                            color: Colors.grey.shade200,
                                            child: const Icon(
                                              Icons.shopping_bag,
                                            ),
                                          ),
                                    ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      _qtyButton(
                                        icon: Icons.remove,
                                        onTap: () =>
                                            _changeQuantity(item.id, -1),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        child: Text(
                                          "${item.quantity}",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      _qtyButton(
                                        icon: Icons.add,
                                        onTap: () =>
                                            _changeQuantity(item.id, 1),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        onPressed: () => _removeItem(item.id),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.redAccent,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "MK ${(item.product.price * item.quantity).toStringAsFixed(0)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  const Divider(),

                  // Price Breakdown
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      children: [
                        _priceRow("Subtotal", subtotal),
                        const SizedBox(height: 8),
                        _priceRow("Delivery", delivery),
                        const Divider(height: 20),
                        _priceRow("Total", total, isTotal: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // =========================
            // DELIVERY MODE
            // =========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Delivery Mode",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  _deliveryOption(
                    title: "Take-at-shop – Limbe Store",
                    subtitle: "Collect your order from the Limbe Store",
                    value: "shop",
                    price: "FREE",
                    icon: Icons.store,
                  ),
                  const Divider(),
                  _deliveryOption(
                    title: "Courier Delivery",
                    subtitle: "Have your order delivered to you",
                    value: "courier",
                    price: "MK 2,000",
                    icon: Icons.delivery_dining,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // =========================
            // PAYMENT MODE
            // =========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Mode of Payment",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),
                  _paymentOption("Airtel Money", "assets/images/airtel2.jpg"),
                  const SizedBox(height: 10),
                  _paymentOption("TNM Mpamba", "assets/images/tnm.jpg"),
                  const SizedBox(height: 10),
                  if (selectedPayment != null) ...[
                    const SizedBox(height: 25),
                    const Divider(),
                    const SizedBox(height: 15),
                    Text(
                      "Phone Number",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: paymentController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: selectedPayment == "Airtel Money"
                            ? "Airtel Money number"
                            : "TNM Mpamba number",
                        prefixIcon: Icon(
                          Icons.phone_android_outlined,
                          color: const Color(0xFF10B981),
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF10B981),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: isSubmitting ? null : _startPayment,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Place order and pay'),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Future<void> _startPayment() async {
    final isAirtel = selectedPayment == 'Airtel Money';
    final isTnm = selectedPayment == 'TNM Mpamba';
    if (!isAirtel && !isTnm) {
      _showMessage('Choose Airtel Money or TNM Mpamba.');
      return;
    }
    final normalizedPhone = PaymentPhoneValidator.normalize(
      paymentController.text,
      operator: isAirtel ? 'airtel' : 'tnm',
    );
    if (normalizedPhone == null) {
      _showMessage(
        'Enter a valid Malawi mobile number, for example 0991234567.',
      );
      return;
    }

    setState(() => isSubmitting = true);
    String? orderId;
    try {
      final order = await paymentApi.createOrder(
        deliveryMethod: selectedDelivery,
      );
      orderId = order.id;
      await secureStorage.savePendingPaymentOrderId(order.id);
      final payment = await paymentApi.initializePayment(
        orderId: order.id,
        operator: isAirtel ? 'airtel' : 'tnm',
        mobile: normalizedPhone,
      );
      if (!mounted) return;
      await _openPaymentStatus(order.id, paymentId: payment.id);
      await loadCart();
    } catch (error) {
      if (mounted && orderId != null) {
        try {
          final payment = await paymentApi.getOrderPaymentStatus(orderId);
          if (!mounted) return;
          await _openPaymentStatus(orderId, paymentId: payment.id);
          await loadCart();
        } on ApiException catch (statusError) {
          if (statusError.statusCode == 404) {
            await secureStorage.clearPendingPaymentOrderId();
          }
          if (mounted) _showMessage(error.toString());
        } catch (_) {
          if (mounted) _showMessage(error.toString());
        }
      } else if (mounted) {
        _showMessage(error.toString());
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  Future<void> _resumePendingPayment() async {
    final orderId = await secureStorage.getPendingPaymentOrderId();
    if (!mounted || orderId == null || orderId.isEmpty) return;
    await _openPaymentStatus(orderId);
  }

  Future<void> _openPaymentStatus(String orderId, {String? paymentId}) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            PaymentStatusScreen(paymentId: paymentId, orderId: orderId),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // =====================================================
  // HELPER WIDGETS
  // =====================================================

  Widget _qtyButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 18, color: const Color(0xFF0F172A)),
        ),
      ),
    );
  }

  Widget _priceRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.black : Colors.grey.shade700,
          ),
        ),
        Text(
          "MK ${amount.toStringAsFixed(isTotal ? 2 : 0)}",
          style: TextStyle(
            fontSize: isTotal ? 18 : 15,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? const Color(0xFF10B981) : Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _deliveryOption({
    required String title,
    required String subtitle,
    required String value,
    required String price,
    required IconData icon,
  }) {
    return InkWell(
      onTap: () => setState(() => selectedDelivery = value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Radio<String>(
              value: value,
              activeColor: const Color(0xFF10B981),
              groupValue: selectedDelivery,
              onChanged: (v) => setState(() => selectedDelivery = v!),
            ),
            Icon(icon, size: 24, color: const Color(0xFF0F172A)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _paymentOption(String name, String assetPath) {
    bool isSelected = selectedPayment == name;
    return InkWell(
      onTap: () {
        setState(() {
          selectedPayment = name;
          paymentController.clear();
        });
      },
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFECFDF5) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected ? const Color(0xFF10B981) : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                assetPath,
                height: 40,
                width: 40,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 15),
            Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 20)
            else
              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
