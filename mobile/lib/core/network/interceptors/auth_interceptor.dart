import 'package:dio/dio.dart';
import 'package:mobile/core/services/storage_service.dart';

class AuthInterceptor extends Interceptor {
  final StorageService storage;

  AuthInterceptor({required this.storage});

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final isAuthEndpoint = options.path.contains('Account/authenticate') ||
        options.path.contains('Account/register') ||
        options.path.contains('Account/forgot-password') ||
        options.path.contains('Account/reset-password');

    if (!isAuthEndpoint) {
      final token = await storage.getAccessToken();

      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }
}








