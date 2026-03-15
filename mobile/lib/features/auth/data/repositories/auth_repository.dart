import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/features/auth/data/models/enum_model.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/network/interceptors/error_interceptor.dart';
import '../models/auth_request_models.dart';
import '../models/auth_response_model.dart';

class AuthRepository {
  final Dio _dio;
  final FlutterSecureStorage _storage;

  AuthRepository()
    : _dio = DioClient.instance.dio,
      _storage = DioClient.instance.storage;

  // ─── Login ───
  Future<AuthResponseModel> login(LoginRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.authenticate,
      data: request.toJson(),
    );

    final authResponse = AuthResponseModel.fromJson(response.data);
    await _saveTokens(authResponse);
    return authResponse;
  }

  // ─── Register ───
  Future<AuthResponseModel> register(RegisterRequest request) async {
    await _dio.post(ApiEndpoints.register, data: request.toJson());

    // Register sonrası otomatik login yap
    final loginResponse = await _dio.post(
      ApiEndpoints.authenticate,
      data: {'email': request.email, 'password': request.password},
    );

    final authResponse = AuthResponseModel.fromJson(loginResponse.data);
    await _saveTokens(authResponse);
    return authResponse;
  }

  // ─── Forgot Password ───
  Future<String> forgotPassword(ForgotPasswordRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.forgotPassword,
      data: request.toJson(),
    );

    // Response'dan token'ı çek
    if (response.data is Map && response.data['body'] != null) {
      final body = response.data['body'] as String;
      final tokenStart = body.indexOf(' - ') + 3;
      return body.substring(tokenStart);
    }
    throw ApiException(message: 'Token alınamadı.');
  }

  // ─── Reset Password ───
  Future<String> resetPassword(ResetPasswordRequest request) async {
    final response = await _dio.post(
      ApiEndpoints.resetPassword,
      data: request.toJson(),
    );

    if (response.data is String) return response.data;
    return 'Şifreniz başarıyla sıfırlandı.';
  }

  // ─── Refresh Token ───
  Future<AuthResponseModel> refreshToken() async {
    final storedRefreshToken = await _storage.read(key: 'refresh_token');
    if (storedRefreshToken == null) {
      throw ApiException(
        message: 'Oturum süresi doldu. Lütfen tekrar giriş yapın.',
      );
    }

    final response = await _dio.post(
      ApiEndpoints.refreshToken,
      data: '"$storedRefreshToken"',
    );

    final authResponse = AuthResponseModel.fromJson(response.data);
    await _saveTokens(authResponse);
    return authResponse;
  }

  // ─── Logout ───
  Future<void> logout() async {
    try {
      final storedRefreshToken = await _storage.read(key: 'refresh_token');
      if (storedRefreshToken != null) {
        await _dio.post(ApiEndpoints.logout, data: '"$storedRefreshToken"');
      }
    } catch (_) {
      // Logout başarısız olsa bile local token'ları temizle
    } finally {
      await clearTokens();
    }
  }

  // ─── Token Yönetimi ───
  Future<void> _saveTokens(AuthResponseModel response) async {
    await _storage.write(key: 'access_token', value: response.jwToken);
    await _storage.write(key: 'refresh_token', value: response.refreshToken);
    await _storage.write(key: 'user_id', value: response.id);
    await _storage.write(key: 'user_email', value: response.email);
    await _storage.write(key: 'user_name', value: response.userName);
    await _storage.write(key: 'first_name', value: response.firstName);
    await _storage.write(key: 'last_name', value: response.lastName);
  }

  Future<void> clearTokens() async {
    await _storage.deleteAll();
  }

  // ─── Avatar Upload ───
  Future<String> uploadAvatar(String filePath) async {
    final fileName = filePath.split('/').last;
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(filePath, filename: fileName),
    });

    final response = await _dio.post(ApiEndpoints.uploadAvatar, data: formData);

    if (response.data != null && response.data['avatarUrl'] != null) {
      return response.data['avatarUrl'];
    }
    throw ApiException(message: 'Avatar yükleme başarısız oldu.');
  }

  Future<String> updateProfile({
    String? bio,
    int? universite,
    int? departman,
    String? avatarUrl,
  }) async {
    final response = await _dio.put(
      ApiEndpoints.getProfile,
      data: {
        if (bio != null) 'bio': bio,
        if (universite != null) 'universite': universite,
        if (departman != null) 'departman': departman,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      },
    );

    if (response.data != null && response.data['message'] != null) {
      return response.data['message'];
    }
    return 'Profil başarıyla güncellendi.';
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _dio.get(ApiEndpoints.getProfile);
    return response.data as Map<String, dynamic>;
  }

  Future<List<EnumModel>> getUniversities() async {
    final response = await _dio.get(ApiEndpoints.universities);
    return (response.data as List).map((e) => EnumModel.fromJson(e)).toList();
  }

  Future<List<EnumModel>> getDepartments() async {
    final response = await _dio.get(ApiEndpoints.departments);
    return (response.data as List).map((e) => EnumModel.fromJson(e)).toList();
  }

  Future<bool> hasValidToken() async {
    final token = await _storage.read(key: 'access_token');
    return token != null && token.isNotEmpty;
  }
}
