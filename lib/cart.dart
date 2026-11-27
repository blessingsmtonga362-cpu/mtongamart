import 'package:flutter/material.dart';
import 'models/cart.dart' as model;
import 'service/cart_api.dart';
import 'service/payment_api.dart';
import 'payment_status_screen.dart';
import 'payment_phone_validator.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/network/api_exceptions.dart';
import 'theme/app_theme.dart';
import 'features/authentication/presentation/widgets/mtonga_mart_logo.dart';
import 'features/authentication/presentation/screens/login_screen.dart';
import 'widgets/loading_skeletons.dart';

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
  bool requiresSignIn = false;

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
        requiresSignIn = false;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        errorMessage = e.toString();
        requiresSignIn = e is ApiException && e.statusCode == 401;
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
      return const SingleChildScrollView(child: CartScreenSkeleton());
    }

    if (errorMessage != null) {
      if (requiresSignIn) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_circle_outlined, size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'You are not signed in',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to view your cart and continue shopping.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 200,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginScreen()),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: authNavy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      }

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
                  backgroundColor: authNavy,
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
                backgroundColor: authNavy,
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

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Refresh
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Your cart",
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.7,
                          color: AppTheme.ink,
                        ),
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
                      borderRadius: BorderRadius.circular(24),
                      color: AppTheme.surface,
                      boxShadow: const [AppTheme.cardShadow],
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
                                            errorBuilder:
                                                (
                                                  context,
                                                  error,
                                                  stack,
                                                ) => Container(
                                                  height: 70,
                                                  width: 70,
                                                  color:
                                                      AppTheme.imagePlaceholder,
                                                  child: const Icon(
                                                    Icons.shopping_bag_outlined,
                                                    color: AppTheme.mutedInk,
                                                  ),
                                                ),
                                          )
                                        : Image.asset(
                                            item.product.image,
                                            height: 70,
                                            width: 70,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (
                                                  context,
                                                  error,
                                                  stack,
                                                ) => Container(
                                                  height: 70,
                                                  width: 70,
                                                  color:
                                                      AppTheme.imagePlaceholder,
                                                  child: const Icon(
                                                    Icons.shopping_bag_outlined,
                                                    color: AppTheme.mutedInk,
                                                  ),
                                                ),
                                          ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.product.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.ink,
                                            fontSize: 16,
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
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                              onPressed: () =>
                                                  _removeItem(item.id),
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
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.forest,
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
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.line, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Delivery Mode",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        _deliveryOption(
                          title: "Collect at our shop",
                          subtitle: "Pick up your order when it's ready",
                          value: "shop",
                          price: "FREE",
                          icon: Icons.store,
                        ),
                        const Divider(),
                        _deliveryOption(
                          title: "Delivery to my address",
                          subtitle: "We bring it to your door",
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
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppTheme.line, width: 1.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Mode of Payment",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 15),
                        _paymentOption(
                          "Airtel Money",
                          "assets/images/airtel2.jpg",
                        ),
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
                                borderSide: BorderSide(
                                  color: Colors.grey.shade200,
                                ),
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
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            boxShadow: [
              BoxShadow(
                color: Color(0x120B2545),
                blurRadius: 18,
                offset: Offset(0, -5),
              ),
            ],
          ),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSubmitting ? null : _startPayment,
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text('Pay MWK ${total.toStringAsFixed(0)}'),
            ),
          ),
        ),
      ],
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
    final isAdd = icon == Icons.add;
    return Material(
      color: isAdd ? AppTheme.ink : Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            size: 18,
            color: isAdd ? Colors.white : AppTheme.ink,
          ),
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
          label == "Delivery" && selectedDelivery == "shop"
              ? "Free"
              : "MK ${amount.toStringAsFixed(isTotal ? 2 : 0)}",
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
    final selected = selectedDelivery == value;
    return InkWell(
      onTap: () => setState(() => selectedDelivery = value),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.selectedTint : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppTheme.forest : AppTheme.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: selected ? AppTheme.greenTint : AppTheme.paper,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 23,
                color: selected ? AppTheme.forest : AppTheme.mutedInk,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.mutedInk,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: value == 'shop' ? AppTheme.forest : AppTheme.ink,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppTheme.forest : AppTheme.line,
              size: 24,
            ),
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
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.selectedTint : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppTheme.forest : AppTheme.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset(
                assetPath,
                height: 44,
                width: 44,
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
              const Icon(
                Icons.radio_button_checked,
                color: AppTheme.forest,
                size: 24,
              )
            else
              const Icon(
                Icons.radio_button_off,
                size: 24,
                color: AppTheme.line,
              ),
          ],
        ),
      ),
    );
  }
}
