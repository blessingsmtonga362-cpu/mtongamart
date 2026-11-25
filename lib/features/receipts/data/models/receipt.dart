class ReceiptItem {
  final String productName;
  final int quantity;
  final num unitPrice;
  final num totalPrice;

  const ReceiptItem({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory ReceiptItem.fromJson(Map<String, dynamic> json) => ReceiptItem(
    productName: (json['productName'] ?? json['name'] ?? 'Item').toString(),
    quantity: _intValue(json['quantity']),
    unitPrice: _numValue(json['unitPrice']),
    totalPrice: _numValue(json['totalPrice'] ?? json['lineTotal']),
  );
}

class Receipt {
  final String id;
  final String receiptNumber;
  final String orderId;
  final String status;
  final String currency;
  final num amountPaid;
  final num subtotal;
  final num deliveryFee;
  final String paymentMethod;
  final String paymentReference;
  final String customerName;
  final String customerEmail;
  final String? customerPhone;
  final String? deliveryMethod;
  final DateTime? issuedAt;
  final String emailStatus;
  final List<ReceiptItem> items;

  const Receipt({
    required this.id,
    required this.receiptNumber,
    required this.orderId,
    required this.status,
    required this.currency,
    required this.amountPaid,
    required this.subtotal,
    required this.deliveryFee,
    required this.paymentMethod,
    required this.paymentReference,
    required this.customerName,
    required this.customerEmail,
    this.customerPhone,
    this.deliveryMethod,
    this.issuedAt,
    required this.emailStatus,
    required this.items,
  });

  factory Receipt.fromJson(Map<String, dynamic> json) {
    final rawItems =
        json['items'] ?? json['itemSnapshot'] ?? json['purchasedItems'];
    return Receipt(
      id: (json['id'] ?? '').toString(),
      receiptNumber: (json['receiptNumber'] ?? '').toString(),
      orderId:
          (json['orderId'] ??
                  (json['order'] is Map ? json['order']['id'] : null) ??
                  '')
              .toString(),
      status: (json['status'] ?? 'PAID').toString(),
      currency: (json['currency'] ?? 'MWK').toString(),
      amountPaid: _numValue(
        json['amountPaid'] ?? json['totalAmount'] ?? json['total'],
      ),
      subtotal: _numValue(json['subtotal']),
      deliveryFee: _numValue(json['deliveryFee']),
      paymentMethod: (json['paymentMethod'] ?? '').toString(),
      paymentReference: (json['paymentReference'] ?? '').toString(),
      customerName: (json['customerName'] ?? '').toString(),
      customerEmail: (json['customerEmail'] ?? '').toString(),
      customerPhone: json['customerPhone']?.toString(),
      deliveryMethod: json['deliveryMethod']?.toString(),
      issuedAt: DateTime.tryParse(
        (json['issuedAt'] ?? json['createdAt'] ?? '').toString(),
      ),
      emailStatus: (json['emailStatus'] ?? 'PENDING').toString().toUpperCase(),
      items: rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) =>
                      ReceiptItem.fromJson(Map<String, dynamic>.from(item)),
                )
                .toList()
          : const [],
    );
  }
}

int _intValue(dynamic value) =>
    value is num ? value.toInt() : int.tryParse(value?.toString() ?? '') ?? 0;
num _numValue(dynamic value) =>
    value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
