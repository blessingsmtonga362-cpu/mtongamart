class PaymentPhoneValidator {
  static String? normalize(String input, {required String operator}) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    final national = digits.startsWith('265') ? digits.substring(3) : digits;
    final local = national.startsWith('0') ? national : '0$national';
    final pattern = operator == 'airtel'
        ? RegExp(r'^(?:098|099)[0-9]{7}$')
        : operator == 'tnm'
        ? RegExp(r'^(?:088|089)[0-9]{7}$')
        : null;
    if (pattern == null || !pattern.hasMatch(local)) return null;
    // PayChangu Direct Mobile Money expects the national number format (0XX...).
    return local;
  }
}
