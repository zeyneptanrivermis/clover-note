import 'package:dio/dio.dart';
import '../../../../core/network/network.dart';
import '../models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthModel> login(String email, String password);
  Future<AuthModel> register(String email, String password, String name, String surname, String userName);
  Future<void> logout(String refreshToken);
  Future<void> confirmEmail(String userId, String code);
  Future<String> forgotPassword(String email);
  Future<String> resetPassword(String email, String password, String token);
  Future<AuthModel> refreshToken(String refreshToken);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<AuthModel> login(String email, String password) async {
    final response = await dio.post(
      ApiEndpoints.authenticate,
      data: {'email': email, 'password': password},
    );
    return AuthModel.fromJson(response.data);
  }

  @override
  Future<AuthModel> register(String email, String password, String name, String surname, String userName) async {
    await dio.post(
      ApiEndpoints.register,
      data: {
        'email': email,
        'password': password,
        'firstName': name,
        'lastName': surname,
        'userName': userName,
        'confirmPassword': password,
      },
    );
    return login(email, password);
  }

  @override
  Future<void> logout(String refreshToken) async {
    await dio.post(ApiEndpoints.logout, data: '"$refreshToken"');
  }

  @override
  Future<void> confirmEmail(String userId, String code) async {
    await dio.get(
      ApiEndpoints.confirmEmail,
      queryParameters: {'userId': userId, 'code': code},
    );
  }

  @override
  Future<String> forgotPassword(String email) async {
    final response = await dio.post(
      ApiEndpoints.forgotPassword,
      data: {'email': email},
    );
    if (response.data is Map && response.data['body'] != null) {
      final body = response.data['body'] as String;
      final tokenStart = body.indexOf(' - ') + 3;
      return body.substring(tokenStart);
    }
    throw Exception('Token alınamadı.');
  }

  @override
  Future<String> resetPassword(String email, String password, String token) async {
    final response = await dio.post(
      ApiEndpoints.resetPassword,
      data: {
        'email': email,
        'password': password,
        'confirmPassword': password,
        'token': token,
      },
    );
    return response.data is String ? response.data : 'Şifreniz başarıyla sıfırlandı.';
  }

  @override
  Future<AuthModel> refreshToken(String refreshToken) async {
    final response = await dio.post(
      ApiEndpoints.refreshToken,
      data: '"$refreshToken"',
    );
    return AuthModel.fromJson(response.data);
  }
}
