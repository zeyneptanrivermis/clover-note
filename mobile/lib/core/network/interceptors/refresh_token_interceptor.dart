import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api_endpoints.dart';

class RefreshTokenInterceptor extends Interceptor {
  final Dio dio;
  final FlutterSecureStorage storage;

  RefreshTokenInterceptor({required this.dio, required this.storage});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await storage.read(key: 'refresh_token');

        if (refreshToken == null || refreshToken.isEmpty) {
          await _clearTokensAndLogout();
          return handler.next(err);
        }

        // Yeni bir Dio instance ile refresh isteği at (interceptor döngüsünü önler)
        final refreshDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
        final response = await refreshDio.post(
          ApiEndpoints.refreshToken,
          data: refreshToken,
        );

        final newAccessToken = response.data['jwToken'];
        final newRefreshToken = response.data['refreshToken'];

        await storage.write(key: 'access_token', value: newAccessToken);
        await storage.write(key: 'refresh_token', value: newRefreshToken);

        // Orijinal isteği yeni token ile tekrarla
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        final retryResponse = await dio.fetch(retryOptions);
        return handler.resolve(retryResponse);
      } catch (_) {
        await _clearTokensAndLogout();
        return handler.next(err);
      }
    }

    return handler.next(err);
  }

  Future<void> _clearTokensAndLogout() async {
    await storage.delete(key: 'access_token');
    await storage.delete(key: 'refresh_token');
    // Gerekirse navigasyon eklenebilir
  }
}