class ApiEndpoints {
  // Flutter Web (tarayıcı) için localhost kullan
  // Android emülatör için 10.0.2.2 kullanılır, ama web'de localhost yeterli
  static const String baseUrl = 'https://localhost:9001/api';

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
  static const String universities = '/Enum/universities';
  static const String departments = '/Enum/departments';
}
