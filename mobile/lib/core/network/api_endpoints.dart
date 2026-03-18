class ApiEndpoints {
  // Flutter Web (tarayıcı) için localhost kullan
  // Android emülatör için 10.0.2.2 kullanılır, ama web'de localhost yeterli
  static const String serverUrl = 'https://10.0.2.2:9001';
  static const String baseUrl = '$serverUrl/api';

  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$serverUrl$cleanPath';
  }

  // Auth
  static const String authenticate = '/Account/authenticate';
  static const String register = '/Account/register';
  static const String confirmEmail = '/Account/confirm-email';
  static const String forgotPassword = '/Account/forgot-password';
  static const String resetPassword = '/Account/reset-password';
  static const String refreshToken = '/Account/refresh-token';
  static const String logout = '/Account/logout';

  // Profile
  static const String uploadAvatar = '/profile/avatar';
  static const String getProfile = '/profile';
  static const String updateInterests = '/Profile/interests';
  static const String universities = '/Enum/universities';
  static const String departments = '/Enum/departments';
  static const String interestsEnum = '/Enum/interests';
}
