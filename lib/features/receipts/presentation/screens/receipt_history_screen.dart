import 'package:flutter/material.dart';
import '../../data/models/receipt.dart';
import '../../data/services/receipt_api_service.dart';
import 'receipt_details_screen.dart';

class ReceiptHistoryScreen extends StatefulWidget {
  const ReceiptHistoryScreen({super.key});
  @override
  State<ReceiptHistoryScreen> createState() => _ReceiptHistoryScreenState();
}

class _ReceiptHistoryScreenState extends State<ReceiptHistoryScreen> {
  final _service = ReceiptApiService();
  late Future<List<Receipt>> _receipts = _service.getReceipts();

  void _reload() => setState(() => _receipts = _service.getReceipts());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My receipts')),
    body: FutureBuilder<List<Receipt>>(
      future: _receipts,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _StateMessage(
            icon: Icons.cloud_off_outlined,
            message: 'Could not load receipts.',
            action: _reload,
          );
        }
        final receipts = snapshot.data ?? const <Receipt>[];
        if (receipts.isEmpty) {
          return const _StateMessage(
            icon: Icons.receipt_long_outlined,
            message: 'Your paid orders will appear here as receipts.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: receipts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final receipt = receipts[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.receipt_long_outlined),
                  ),
                  title: Text(
                    receipt.receiptNumber.isEmpty
                        ? 'Receipt'
                        : receipt.receiptNumber,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${receipt.issuedAt == null ? 'Date unavailable' : _date(receipt.issuedAt!)}  •  ${_money(receipt.amountPaid, receipt.currency)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReceiptDetailsScreen(
                        receiptId: receipt.id,
                        initialReceipt: receipt,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}

class _StateMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? action;
  const _StateMessage({required this.icon, required this.message, this.action});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: action,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ],
      ),
    ),
  );
}

String _money(num value, String currency) =>
    '$currency ${value.toStringAsFixed(2)}';
String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
