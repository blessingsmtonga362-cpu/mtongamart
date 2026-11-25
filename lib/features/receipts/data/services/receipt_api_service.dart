import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../../core/network/api_client.dart';
import '../models/receipt.dart';

class ReceiptApiService {
  final ApiClient _client;
  ReceiptApiService({ApiClient? client}) : _client = client ?? ApiClient();

  Future<List<Receipt>> getReceipts() async {
    final response = await _client.get('/receipts', requiresAuth: true);
    var payload = response;
    if (payload is Map) {
      payload = payload['data'] ?? payload['receipts'] ?? payload['items'];
      if (payload is Map) {
        payload = payload['receipts'] ?? payload['items'] ?? payload['data'];
      }
    }
    if (payload is! List) {
      throw const FormatException('Receipt history response is invalid.');
    }
    return payload
        .whereType<Map>()
        .map((json) => Receipt.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  Future<Receipt> getReceipt(String id) async {
    final response = await _client.get(
      '/receipts/${Uri.encodeComponent(id)}',
      requiresAuth: true,
    );
    final payload = response is Map && response['data'] is Map
        ? response['data']
        : response;
    if (payload is! Map) {
      throw const FormatException('Receipt response is invalid.');
    }
    return Receipt.fromJson(Map<String, dynamic>.from(payload));
  }

  Future<File> downloadReceipt(Receipt receipt) async {
    final response = await _client.getBytes(
      '/receipts/${Uri.encodeComponent(receipt.id)}/download',
    );
    final directory = await getApplicationDocumentsDirectory();
    final safeNumber = receipt.receiptNumber.replaceAll(
      RegExp(r'[^A-Za-z0-9_-]'),
      '_',
    );
    final file = File(
      '${directory.path}${Platform.pathSeparator}MtongaMart_Receipt_$safeNumber.pdf',
    );
    await file.writeAsBytes(response.bodyBytes, flush: true);
    return file;
  }

  Future<void> resendEmail(String id) async {
    await _client.post(
      '/receipts/${Uri.encodeComponent(id)}/resend-email',
      requiresAuth: true,
    );
  }
}
