class ApiConfig {
  // Override per machine/device with --dart-define=API_BASE_URL=http://HOST_IP:3000.
  // The default is this development machine's current Wi-Fi IPv4 address.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://mtongamart-api.onrender.com',
  );
  static const Duration timeout = Duration(seconds: 120);

  static String mediaUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || value.isEmpty) return value;
    if (uri.hasScheme) {
      if (uri.path.startsWith('/uploads/')) {
        return Uri.parse(baseUrl).resolve(uri.path).toString();
      }
      return value;
    }
    return Uri.parse(baseUrl).resolve(value).toString();
  }

  // Auth endpoints
  static const String signup = '/auth/signup';
  static const String signin = '/auth/signin';
  static const String verifyEmail = '/auth/verify-email';
  static const String resendVerification = '/auth/resend-verification';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';
  static const String refresh = '/auth/refresh';
  static const String logout = '/auth/logout';

  // User profile endpoint
  static const String userMe = '/user/me';
}
