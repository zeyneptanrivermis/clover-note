import 'package:dio/dio.dart';
import 'package:mobile/core/services/storage_service.dart';
import '../api/api_endpoints.dart';

class RefreshTokenInterceptor extends Interceptor {
  final Dio dio;
  final StorageService storage;

  RefreshTokenInterceptor({required this.dio, required this.storage});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      try {
        final refreshToken = await storage.getRefreshToken();

        if (refreshToken == null || refreshToken.isEmpty) {
          await storage.clearAuth();
          return handler.next(err);
        }

        final refreshDio = Dio(BaseOptions(baseUrl: ApiEndpoints.baseUrl));
        final response = await refreshDio.post(
          ApiEndpoints.refreshToken,
          data: refreshToken,
        );

        final newAccessToken = response.data['jwToken'];
        final newRefreshToken = response.data['refreshToken'];

        await storage.saveAccessToken(newAccessToken);
        await storage.saveRefreshToken(newRefreshToken);

        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        final retryResponse = await dio.fetch(retryOptions);
        return handler.resolve(retryResponse);
      } catch (_) {
        await storage.clearAuth();
        return handler.next(err);
      }
    }

    return handler.next(err);
  }
}







