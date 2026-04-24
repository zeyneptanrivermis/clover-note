import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:state_notifier/state_notifier.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/forgot_password_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';

// ─── Dependency Injection (Providers) ───

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.read(authRemoteDataSourceProvider),
    storageService: StorageService(),
  );
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.read(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.read(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.read(authRepositoryProvider));
});

final forgotPasswordUseCaseProvider = Provider<ForgotPasswordUseCase>((ref) {
  return ForgotPasswordUseCase(ref.read(authRepositoryProvider));
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.read(authRepositoryProvider));
});

// ─── State Management ───

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    loginUseCase: ref.read(loginUseCaseProvider),
    registerUseCase: ref.read(registerUseCaseProvider),
    logoutUseCase: ref.read(logoutUseCaseProvider),
    forgotPasswordUseCase: ref.read(forgotPasswordUseCaseProvider),
    resetPasswordUseCase: ref.read(resetPasswordUseCaseProvider),
    storageService: StorageService(),
  );
});

class AuthState {
  final bool isLoading;
  final String? errorMessage;
  final String? successMessage;
  final UserEntity? user;

  AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? successMessage,
    UserEntity? user,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage, // Reset on new state
      successMessage: successMessage, // Reset on new state
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final ForgotPasswordUseCase _forgotPasswordUseCase;
  final ResetPasswordUseCase _resetPasswordUseCase;
  final StorageService _storageService;

  AuthNotifier({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required ForgotPasswordUseCase forgotPasswordUseCase,
    required ResetPasswordUseCase resetPasswordUseCase,
    required StorageService storageService,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _forgotPasswordUseCase = forgotPasswordUseCase,
        _resetPasswordUseCase = resetPasswordUseCase,
        _storageService = storageService,
        super(AuthState());

  Future<void> loadUserFromStorage() async {
    final id = await _storageService.read(StorageKeys.userId) ?? '';
    final appUserId = await _storageService.read(StorageKeys.appUserId) ?? '';
    if (id.isEmpty && appUserId.isEmpty) return;
    final user = UserEntity(
      id: id,
      appUserId: appUserId,
      email: await _storageService.read(StorageKeys.userEmail) ?? '',
      userName: await _storageService.read(StorageKeys.userName) ?? '',
      firstName: await _storageService.read(StorageKeys.firstName) ?? '',
      lastName: await _storageService.read(StorageKeys.lastName) ?? '',
      roles: const [],
      avatarUrl: await _storageService.read(StorageKeys.userAvatar),
    );
    state = state.copyWith(user: user);
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    final result = await _loginUseCase(LoginParams(email: email, password: password));
    
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return false;
      },
      (user) {
        state = state.copyWith(isLoading: false, user: user);
        return true;
      },
    );
  }

  Future<bool> register(String email, String password, String name, String surname, String userName) async {
    state = state.copyWith(isLoading: true);
    final result = await _registerUseCase(RegisterParams(
      email: email,
      password: password,
      name: name,
      surname: surname,
      userName: userName,
    ));

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return false;
      },
      (user) {
        state = state.copyWith(isLoading: false, user: user, successMessage: 'Kayıt başarılı!');
        return true;
      },
    );
  }

  Future<void> logout() async {
    await _logoutUseCase(NoParams());
    state = AuthState();
  }

  Future<String?> forgotPassword(String email) async {
    state = state.copyWith(isLoading: true);
    final result = await _forgotPasswordUseCase(email);
    
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return null;
      },
      (token) {
        state = state.copyWith(isLoading: false);
        return token;
      },
    );
  }

  Future<bool> resetPassword(String email, String password, String token) async {
    state = state.copyWith(isLoading: true);
    final result = await _resetPasswordUseCase(ResetPasswordParams(
      email: email,
      password: password,
      token: token,
    ));

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, errorMessage: failure.message);
        return false;
      },
      (successMsg) {
        state = state.copyWith(isLoading: false, successMessage: successMsg);
        return true;
      },
    );
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}








