import 'dart:async';

import 'package:flutter/material.dart';
import 'features/authentication/presentation/widgets/mtonga_mart_logo.dart';

import 'core/storage/secure_storage_service.dart';
import 'core/network/api_exceptions.dart';
import 'service/payment_api.dart';
import 'features/receipts/data/models/receipt.dart';
import 'features/receipts/data/services/receipt_api_service.dart';
import 'features/receipts/presentation/screens/receipt_details_screen.dart';

class PaymentStatusScreen extends StatefulWidget {
  final String? paymentId;
  final String orderId;

  const PaymentStatusScreen({super.key, this.paymentId, required this.orderId});

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen> {
  final PaymentApi _paymentApi = PaymentApi();
  final SecureStorageService _storage = SecureStorageService();
  final ReceiptApiService _receiptApi = ReceiptApiService();
  Timer? _pollTimer;
  Timer? _receiptPollTimer;
  String _status = 'PENDING';
  bool _isChecking = false;
  String? _error;
  Receipt? _receipt;
  bool _checkingReceipt = false;
  bool _openingReceipt = false;

  bool get _isTerminal => const {
    'SUCCESSFUL',
    'FAILED',
    'CANCELLED',
    'NOT_STARTED',
  }.contains(_status);

  @override
  void initState() {
    super.initState();
    _checkStatus();
    _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!_isTerminal) _checkStatus();
    });
    _receiptPollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (_status == 'SUCCESSFUL' && _receipt == null) _checkReceipt();
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _receiptPollTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    if (_isChecking || _isTerminal) return;
    setState(() {
      _isChecking = true;
      _error = null;
    });
    try {
      final receipt = widget.paymentId == null
          ? await _paymentApi.getOrderPaymentStatus(widget.orderId)
          : await _paymentApi.getPaymentStatus(widget.paymentId!);
      if (!mounted) return;
      setState(() => _status = receipt.status.toUpperCase());
      if (_status == 'SUCCESSFUL') await _checkReceipt();
      if (_isTerminal) {
        _pollTimer?.cancel();
        await _storage.clearPendingPaymentOrderId();
      }
    } on ApiException catch (error) {
      if (mounted && error.statusCode == 404 && widget.paymentId == null) {
        setState(() => _status = 'NOT_STARTED');
        _pollTimer?.cancel();
        await _storage.clearPendingPaymentOrderId();
      } else if (mounted) {
        setState(() => _error = 'Could not check payment status.');
      }
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not check payment status.');
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  Future<void> _checkReceipt() async {
    if (_checkingReceipt) return;
    setState(() => _checkingReceipt = true);
    try {
      final receipts = await _receiptApi.getReceipts();
      Receipt? matching;
      for (final receipt in receipts) {
        if (receipt.orderId == widget.orderId) {
          matching = receipt;
          break;
        }
      }
      if (mounted) {
        setState(() => _receipt = matching);
        if (matching != null) _openReceipt(matching);
      }
    } catch (_) {
      // Payment is confirmed by the payment endpoint. Receipt generation may still be processing.
    } finally {
      if (mounted) setState(() => _checkingReceipt = false);
    }
  }

  void _openReceipt(Receipt receipt) {
    if (!mounted || _openingReceipt) return;
    _openingReceipt = true;
    _receiptPollTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReceiptDetailsScreen(
            receiptId: receipt.id,
            initialReceipt: receipt,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final successful = _status == 'SUCCESSFUL';
    final failed = _status == 'FAILED' || _status == 'CANCELLED';
    final title = successful
        ? 'Payment confirmed'
        : failed
        ? (_status == 'CANCELLED' ? 'Payment cancelled' : 'Payment failed')
        : _status == 'NOT_STARTED'
        ? 'Payment not started'
        : 'Waiting for payment';
    final icon = successful
        ? Icons.check_circle_outline
        : failed
        ? Icons.error_outline
        : Icons.phone_android;
    final color = successful
        ? Colors.green
        : failed
        ? Colors.redAccent
        : authGreen;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: authBackground,
        foregroundColor: authNavy,
        title: const Text('Payment status'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 72, color: color),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                successful
                    ? 'Order ${widget.orderId} is paid.'
                    : failed
                    ? 'Your order has not been marked as paid.'
                    : _status == 'NOT_STARTED'
                    ? 'Return to your cart to start the payment again.'
                    : 'Approve the payment prompt on your phone. This screen checks with the server automatically.',
                textAlign: TextAlign.center,
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: Colors.redAccent)),
              ],
              const SizedBox(height: 20),
              if (!_isTerminal)
                OutlinedButton.icon(
                  onPressed: _isChecking ? null : _checkStatus,
                  icon: _isChecking
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  label: const Text('Check now'),
                )
              else if (!successful)
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Back to cart'),
                ),
              if (successful && _receipt == null) ...[
                  Text(
                    _checkingReceipt
                        ? 'Preparing your receipt…'
                        : 'Your receipt is being prepared.',
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
