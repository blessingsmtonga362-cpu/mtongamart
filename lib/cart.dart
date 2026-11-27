import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'models/cart.dart' as model;
import 'service/cart_api.dart';
import 'service/payment_api.dart';
import 'payment_status_screen.dart';
import 'payment_phone_validator.dart';
import 'core/storage/secure_storage_service.dart';
import 'core/network/api_exceptions.dart';
import 'theme/app_theme.dart';
import 'features/authentication/presentation/screens/login_screen.dart';
import 'widgets/loading_skeletons.dart';
import 'widgets/store_widgets.dart';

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
                const Icon(
                  Icons.account_circle_outlined,
                  size: 80,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                const Text(
                  'You are not signed in',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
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
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.navy,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
                  backgroundColor: AppColors.navy,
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
                backgroundColor: AppColors.navy,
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

    final phone = paymentController.text;
    final operator = selectedPayment == 'Airtel Money' ? 'airtel' : 'tnm';
    final normalizedPhone = selectedPayment == null
        ? null
        : PaymentPhoneValidator.normalize(phone, operator: operator);
    final expectedPrefix = operator == 'airtel' ? '09' : '08';
    final hasWrongPrefix =
        phone.length >= 2 && !phone.startsWith(expectedPrefix);
    final phoneHint = operator == 'airtel' ? '09XXXXXXXX' : '08XXXXXXXX';

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              8,
              AppSpacing.screen,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 48),
                    const Expanded(
                      child: Text(
                        'Your cart',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Clear cart',
                      onPressed: () async {
                        for (final item in [...items]) {
                          await _removeItem(item.id);
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 17,
                            ),
                          ),
                          const SizedBox(width: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppRadius.image,
                            ),
                            child: ColoredBox(
                              color: AppColors.tint,
                              child: SizedBox(
                                width: 78,
                                height: 78,
                                child: item.product.image.startsWith('http')
                                    ? Image.network(
                                        item.product.image,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.shopping_bag_outlined,
                                          color: AppColors.ink,
                                        ),
                                      )
                                    : Image.asset(
                                        item.product.image,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) => const Icon(
                                          Icons.shopping_bag_outlined,
                                          color: AppColors.ink,
                                        ),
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
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.ink,
                                  ),
                                ),
                                Text(
                                  item.product.category,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                ),
                                Text(
                                  'MKW ${_formatAmount(item.product.price * item.quantity)}',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.green,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  height: 32,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.divider,
                                    ),
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _stepperButton(
                                        Icons.remove,
                                        () => _changeQuantity(item.id, -1),
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      _stepperButton(
                                        Icons.add,
                                        () => _changeQuantity(item.id, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Remove item',
                            onPressed: () => _removeItem(item.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _priceRow('Subtotal', subtotal),
                const SizedBox(height: 8),
                _priceRow('Delivery', delivery),
                const Divider(height: 24),
                _priceRow('Total', total, isTotal: true),
                const SizedBox(height: 22),
                const Text(
                  'Delivery mode',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                _deliveryOption(
                  title: 'Collect at our shop',
                  subtitle: "Pick up your order when it's ready",
                  value: 'shop',
                  price: 'FREE',
                  icon: Icons.store,
                ),
                _deliveryOption(
                  title: 'Delivery to my address',
                  subtitle: 'We bring it to your door',
                  value: 'courier',
                  price: 'MKW 2,000',
                  icon: Icons.delivery_dining,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Pay with mobile money',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                _paymentOption('Airtel Money', 'assets/images/airtel2.jpg'),
                const SizedBox(height: 10),
                _paymentOption('TNM Mpamba', 'assets/images/tnm.jpg'),
                const SizedBox(height: 14),
                const Text(
                  'Phone number',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: paymentController,
                  enabled: selectedPayment != null,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: selectedPayment == null
                        ? 'Choose a payment method'
                        : phoneHint,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasWrongPrefix
                            ? AppColors.red
                            : AppColors.divider,
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasWrongPrefix ? AppColors.red : AppColors.green,
                        width: 1.5,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.divider,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                if (selectedPayment != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    hasWrongPrefix
                        ? 'This method requires a number starting with $expectedPrefix.'
                        : normalizedPhone != null
                        ? "We'll send a payment prompt to $normalizedPhone"
                        : '${phone.length}/10',
                    style: TextStyle(
                      fontSize: 13,
                      color: hasWrongPrefix
                          ? AppColors.red
                          : normalizedPhone != null
                          ? AppColors.green
                          : AppColors.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: PrimaryButton(
              label: selectedPayment != null && normalizedPhone != null
                  ? 'Pay MKW ${_formatAmount(total)}'
                  : 'Checkout',
              onPressed:
                  !isSubmitting &&
                      selectedPayment != null &&
                      normalizedPhone != null
                  ? _startPayment
                  : null,
              child: isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : null,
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

  Widget _stepperButton(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    child: SizedBox(
      width: 42,
      height: 32,
      child: Icon(icon, size: 18, color: AppColors.muted),
    ),
  );

  Widget _priceRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 19 : 15,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? AppColors.green : AppColors.muted,
          ),
        ),
        Text(
          label == "Delivery" && selectedDelivery == "shop"
              ? "Free"
              : "MKW ${_formatAmount(amount)}",
          style: TextStyle(
            fontSize: isTotal ? 19 : 15,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w400,
            color: isTotal ? AppColors.green : AppColors.muted,
            fontFeatures: const [FontFeature.tabularFigures()],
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
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.selectedTint : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.forest : AppTheme.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? AppTheme.greenTint : AppTheme.paper,
                borderRadius: BorderRadius.circular(8),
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
      onTap: () => setState(() => selectedPayment = name),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.selectedTint : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.forest : AppTheme.line,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                assetPath,
                height: 34,
                width: 48,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 15),
            Text(
              name,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
                color: AppColors.muted,
              ),
          ],
        ),
      ),
    );
  }
}

String _formatAmount(double amount) => amount
    .toStringAsFixed(0)
    .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
