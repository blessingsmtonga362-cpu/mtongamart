import 'package:flutter_test/flutter_test.dart';
import 'package:mtongamart/payment_phone_validator.dart';

void main() {
  group('PaymentPhoneValidator', () {
    test('normalizes Airtel local and international formats to PayChangu national format', () {
      expect(
        PaymentPhoneValidator.normalize('099 123 4567', operator: 'airtel'),
        '0991234567',
      );
      expect(
        PaymentPhoneValidator.normalize('+265 98 123 4567', operator: 'airtel'),
        '0981234567',
      );
    });

    test('normalizes TNM numbers and rejects a different operator prefix', () {
      expect(
        PaymentPhoneValidator.normalize('0881234567', operator: 'tnm'),
        '0881234567',
      );
      expect(
        PaymentPhoneValidator.normalize('0991234567', operator: 'tnm'),
        isNull,
      );
    });

    test('rejects malformed numbers and unknown operators', () {
      expect(
        PaymentPhoneValidator.normalize('0991234', operator: 'airtel'),
        isNull,
      );
      expect(
        PaymentPhoneValidator.normalize('0991234567', operator: 'other'),
        isNull,
      );
    });
  });
}
