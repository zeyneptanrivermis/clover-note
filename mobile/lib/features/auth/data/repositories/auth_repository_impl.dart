import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/interceptors/error_interceptor.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final StorageService storageService;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.storageService,
  });

  String _extractErrorMessage(dynamic e, [String defaultMessage = 'Bir hata oluştu.']) {
    if (e is DioException) {
      if (e.error is ApiException) {
        return (e.error as ApiException).message;
      }
      final data = e.response?.data;
      if (data is Map<String, dynamic>) {
        if (data['message'] != null) return data['message'].toString();
        if (data['Message'] != null) return data['Message'].toString();
      }
      if (data is String && data.isNotEmpty) return data;
      return e.message ?? defaultMessage;
    }
    return e.toString();
  }

  @override
  Future<Either<Failure, UserEntity>> login(String email, String password) async {
    try {
      final authModel = await remoteDataSource.login(email, password);
      await _saveTokens(authModel);
      return Right(authModel.toEntity());
    } catch (e) {
      return Left(AuthFailure(_extractErrorMessage(e, 'Giriş yapılamadı.')));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> register(
    String email,
    String password,
    String name,
    String surname,
    String userName,
  ) async {
    try {
      final authModel = await remoteDataSource.register(email, password, name, surname, userName);
      await _saveTokens(authModel);
      return Right(authModel.toEntity());
    } catch (e) {
      return Left(AuthFailure(_extractErrorMessage(e, 'Kayıt işlemi başarısız.')));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final refreshToken = await storageService.getRefreshToken();
      if (refreshToken != null) {
        await remoteDataSource.logout(refreshToken);
      }
      await storageService.clearAll();
      return const Right(null);
    } catch (e) {
      await storageService.clearAll();
      return const Right(null); // Logout always succeeds locally
    }
  }

  @override
  Future<Either<Failure, bool>> hasValidToken() async {
    try {
      final token = await storageService.getAccessToken();
      return Right(token != null && token.isNotEmpty);
    } catch (e) {
      return const Right(false);
    }
  }

  @override
  Future<Either<Failure, void>> confirmEmail(String userId, String code) async {
    try {
      await remoteDataSource.confirmEmail(userId, code);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(_extractErrorMessage(e, 'E-posta doğrulanamadı.')));
    }
  }

  @override
  Future<Either<Failure, String>> forgotPassword(String email) async {
    try {
      final token = await remoteDataSource.forgotPassword(email);
      return Right(token);
    } catch (e) {
      return Left(ServerFailure(_extractErrorMessage(e, 'İşlem başarısız.')));
    }
  }

  @override
  Future<Either<Failure, String>> resetPassword(String email, String password, String token) async {
    try {
      final result = await remoteDataSource.resetPassword(email, password, token);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(_extractErrorMessage(e, 'Şifre sıfırlanamadı.')));
    }
  }

  @override
  Future<Either<Failure, void>> refreshToken() async {
    try {
      final refreshToken = await storageService.getRefreshToken();
      if (refreshToken != null) {
        final authModel = await remoteDataSource.refreshToken(refreshToken);
        await _saveTokens(authModel);
        return const Right(null);
      }
      return Left(AuthFailure('Yenileme tokenı bulunamadı.'));
    } catch (e) {
      return Left(AuthFailure('Token yenileme başarısız: $e'));
    }
  }

  Future<void> _saveTokens(AuthModel model) async {
    await storageService.saveAccessToken(model.jwToken);
    await storageService.saveRefreshToken(model.refreshToken);
    await storageService.write(StorageKeys.userId, model.id);
    await storageService.write(StorageKeys.appUserId, model.appUserId);
    await storageService.write(StorageKeys.userEmail, model.email);
    await storageService.write(StorageKeys.userName, model.userName);
    await storageService.write(StorageKeys.firstName, model.firstName);
    await storageService.write(StorageKeys.lastName, model.lastName);
    if (model.avatarUrl != null) {
      await storageService.write(StorageKeys.userAvatar, model.avatarUrl!);
    }
  }
}








