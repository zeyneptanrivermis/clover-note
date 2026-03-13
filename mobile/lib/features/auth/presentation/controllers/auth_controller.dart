import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../../auth/data/models/auth_request_models.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/domain/auth_state.dart';
import '../../../../core/network/interceptors/error_interceptor.dart';

class AuthController extends ChangeNotifier {
  final AuthRepository _repository;

  AuthController({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  AuthState _state = const AuthState();
  AuthState get state => _state;

  void _setState(AuthState newState) {
    _state = newState;
    notifyListeners();
  }

  // ─── Login ───
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setState(_state.copyWith(status: AuthStatus.loading));

    try {
      final user = await _repository.login(
        LoginRequest(email: email, password: password),
      );

      _setState(AuthState(
        status: AuthStatus.authenticated,
        user: user,
      ));
      return true;
    } catch (e) {
      _setState(AuthState(
        status: AuthStatus.error,
        errorMessage: _extractError(e),
      ));
      return false;
    }
  }

  // ─── Register ───
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    _setState(_state.copyWith(status: AuthStatus.loading));

    try {
      final message = await _repository.register(
        RegisterRequest(
          firstName: firstName,
          lastName: lastName,
          email: email,
          username: username,
          password: password,
          confirmPassword: confirmPassword,
        ),
      );

      _setState(AuthState(
        status: AuthStatus.unauthenticated,
        successMessage: message,
      ));
      return true;
    } catch (e) {
      _setState(AuthState(
        status: AuthStatus.error,
        errorMessage: _extractError(e),
      ));
      return false;
    }
  }

  // ─── Forgot Password ───
  Future<bool> forgotPassword({required String email}) async {
    _setState(_state.copyWith(status: AuthStatus.loading));

    try {
      final message = await _repository.forgotPassword(
        ForgotPasswordRequest(email: email),
      );

      _setState(AuthState(
        status: AuthStatus.unauthenticated,
        successMessage: message,
      ));
      return true;
    } catch (e) {
      _setState(AuthState(
        status: AuthStatus.error,
        errorMessage: _extractError(e),
      ));
      return false;
    }
  }

  // ─── Reset Password ───
  Future<bool> resetPassword({
    required String email,
    required String token,
    required String password,
    required String confirmPassword,
  }) async {
    _setState(_state.copyWith(status: AuthStatus.loading));

    try {
      final message = await _repository.resetPassword(
        ResetPasswordRequest(
          email: email,
          token: token,
          password: password,
          confirmPassword: confirmPassword,
        ),
      );

      _setState(AuthState(
        status: AuthStatus.unauthenticated,
        successMessage: message,
      ));
      return true;
    } catch (e) {
      _setState(AuthState(
        status: AuthStatus.error,
        errorMessage: _extractError(e),
      ));
      return false;
    }
  }

  // ─── Logout ───
  Future<void> logout() async {
    await _repository.logout();
    _setState(const AuthState(status: AuthStatus.unauthenticated));
  }

  // ─── Auto Login (Token Kontrolü) ───
  Future<bool> tryAutoLogin() async {
    final hasToken = await _repository.hasValidToken();
    if (!hasToken) {
      _setState(const AuthState(status: AuthStatus.unauthenticated));
      return false;
    }

    try {
      final user = await _repository.refreshToken();
      _setState(AuthState(
        status: AuthStatus.authenticated,
        user: user,
      ));
      return true;
    } catch (_) {
      await _repository.clearTokens();
      _setState(const AuthState(status: AuthStatus.unauthenticated));
      return false;
    }
  }

  // ─── Hata Mesajı Çıkarma ───
  String _extractError(dynamic error) {
    if (error is DioException && error.error is ApiException) {
      return (error.error as ApiException).message;
    }
    if (error is DioException) {
      return error.message ?? 'Bağlantı hatası oluştu.';
    }
    return error.toString();
  }

  // ─── State Temizleme ───
  void clearError() {
    if (_state.errorMessage != null) {
      _setState(_state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: null,
      ));
    }
  }

  void clearSuccess() {
    if (_state.successMessage != null) {
      _setState(_state.copyWith(successMessage: null));
    }
  }
}
