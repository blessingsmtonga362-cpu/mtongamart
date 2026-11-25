import 'package:flutter_test/flutter_test.dart';
import 'package:mtongamart/features/receipts/data/models/receipt.dart';

void main() {
  group('Receipt.fromJson', () {
    test('parses receipt details and immutable item snapshot', () {
      final receipt = Receipt.fromJson({
        'id': 'receipt-1',
        'receiptNumber': 'MM-2026-000001',
        'orderId': 'order-9',
        'amountPaid': '12500.00',
        'currency': 'MWK',
        'issuedAt': '2026-11-19T10:00:00.000Z',
        'emailStatus': 'SENT',
        'items': [
          {
            'productName': 'Tea',
            'quantity': 2,
            'unitPrice': 5000,
            'totalPrice': 10000,
          },
        ],
      });

      expect(receipt.receiptNumber, 'MM-2026-000001');
      expect(receipt.amountPaid, 12500.0);
      expect(receipt.items.single.productName, 'Tea');
      expect(receipt.items.single.quantity, 2);
      expect(receipt.emailStatus, 'SENT');
    });

    test('handles optional fields and malformed monetary values safely', () {
      final receipt = Receipt.fromJson({
        'id': 'receipt-2',
        'amountPaid': 'invalid',
      });

      expect(receipt.id, 'receipt-2');
      expect(receipt.amountPaid, 0);
      expect(receipt.items, isEmpty);
      expect(receipt.customerPhone, isNull);
    });
  });
}
