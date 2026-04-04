import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException({required this.message, this.statusCode});

  @override
  String toString() => message;
}

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    String message;

    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout) {
      message = 'Bağlantı zaman aşımına uğradı. Lütfen tekrar deneyin.';
    } else if (err.type == DioExceptionType.connectionError) {
      message = 'İnternet bağlantınızı kontrol edin.';
    } else if (err.response != null) {
      message = _parseServerError(err.response!);
    } else {
      message = 'Beklenmeyen bir hata oluştu.';
    }

    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: ApiException(
          message: message,
          statusCode: err.response?.statusCode,
        ),
      ),
    );
  }

  String _parseServerError(Response response) {
    final data = response.data;

    // Backend ApiException mesajını yakala
    if (data is Map<String, dynamic>) {
      if (data.containsKey('message') && data['message'] != null) {
        return data['message'].toString();
      }
      if (data.containsKey('Message') && data['Message'] != null) {
        return data['Message'].toString();
      }
      if (data.containsKey('errors') && data['errors'] is Map) {
        final Map errors = data['errors'] as Map;
        if (errors.isNotEmpty) {
          final firstEntry = errors.entries.first;
          final dynamic errorValue = firstEntry.value;
          if (errorValue is List && errorValue.isNotEmpty) {
            return errorValue.first.toString();
          }
          return errorValue.toString();
        }
      }
    }

    if (data is String && data.isNotEmpty) return data;

    switch (response.statusCode) {
      case 400:
        return 'Geçersiz istek.';
      case 401:
        return 'Oturum süresi doldu. Lütfen tekrar giriş yapın.';
      case 403:
        return 'Bu işlem için yetkiniz yok.';
      case 404:
        return 'İstenen kaynak bulunamadı.';
      case 429:
        return 'Çok fazla istek gönderildi. Lütfen bekleyin.';
      case 500:
        return 'Sunucu hatası. Lütfen daha sonra tekrar deneyin.';
      default:
        return 'Bir hata oluştu (${response.statusCode}).';
    }
  }
}








