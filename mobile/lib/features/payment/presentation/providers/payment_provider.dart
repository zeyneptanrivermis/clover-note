import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../../data/datasources/payment_remote_data_source.dart';
import '../../data/repositories/payment_repository_impl.dart';
import '../../domain/entities/checkout_session_entity.dart';
import '../../domain/entities/paid_access_entity.dart';
import '../../domain/entities/pricing_entity.dart';
import '../../domain/models/grant_access_request.dart';
import '../../domain/models/set_pricing_request.dart';
import '../../domain/repositories/i_payment_repository.dart';
import '../../domain/usecases/create_checkout_session_usecase.dart';
import '../../domain/usecases/deactivate_pricing_usecase.dart';
import '../../domain/usecases/get_my_access_list_usecase.dart';
import '../../domain/usecases/get_pricing_usecase.dart';
import '../../domain/usecases/get_resource_access_list_usecase.dart';
import '../../domain/usecases/grant_access_usecase.dart';
import '../../domain/usecases/revoke_access_usecase.dart';
import '../../domain/usecases/set_pricing_usecase.dart';
import '../../domain/usecases/verify_session_usecase.dart';

// ─── Dependency Injection ───

final paymentRemoteDataSourceProvider = Provider<PaymentRemoteDataSource>((ref) {
  return PaymentRemoteDataSourceImpl(dio: DioClient.instance.dio);
});

final paymentRepositoryProvider = Provider<IPaymentRepository>((ref) {
  return PaymentRepositoryImpl(
    remoteDataSource: ref.read(paymentRemoteDataSourceProvider),
  );
});

final setPricingUseCaseProvider = Provider<SetPricingUseCase>((ref) {
  return SetPricingUseCase(ref.read(paymentRepositoryProvider));
});

final deactivatePricingUseCaseProvider = Provider<DeactivatePricingUseCase>((ref) {
  return DeactivatePricingUseCase(ref.read(paymentRepositoryProvider));
});

final getPricingUseCaseProvider = Provider<GetPricingUseCase>((ref) {
  return GetPricingUseCase(ref.read(paymentRepositoryProvider));
});

final createCheckoutSessionUseCaseProvider = Provider<CreateCheckoutSessionUseCase>((ref) {
  return CreateCheckoutSessionUseCase(ref.read(paymentRepositoryProvider));
});

final grantAccessUseCaseProvider = Provider<GrantAccessUseCase>((ref) {
  return GrantAccessUseCase(ref.read(paymentRepositoryProvider));
});

final revokeAccessUseCaseProvider = Provider<RevokeAccessUseCase>((ref) {
  return RevokeAccessUseCase(ref.read(paymentRepositoryProvider));
});

final verifySessionUseCaseProvider = Provider<VerifySessionUseCase>((ref) {
  return VerifySessionUseCase(ref.read(paymentRepositoryProvider));
});

final getMyAccessListUseCaseProvider = Provider<GetMyAccessListUseCase>((ref) {
  return GetMyAccessListUseCase(ref.read(paymentRepositoryProvider));
});

final getResourceAccessListUseCaseProvider = Provider<GetResourceAccessListUseCase>((ref) {
  return GetResourceAccessListUseCase(ref.read(paymentRepositoryProvider));
});

// ─── State ───

class PaymentState {
  final bool isLoading;
  final String? error;
  final PricingEntity? currentPricing;
  final CheckoutSessionEntity? checkoutSession;
  final List<PaidAccessEntity> myAccessList;
  final List<PaidAccessEntity> resourceAccessList;

  const PaymentState({
    this.isLoading = false,
    this.error,
    this.currentPricing,
    this.checkoutSession,
    this.myAccessList = const [],
    this.resourceAccessList = const [],
  });

  PaymentState copyWith({
    bool? isLoading,
    String? error,
    PricingEntity? currentPricing,
    CheckoutSessionEntity? checkoutSession,
    List<PaidAccessEntity>? myAccessList,
    List<PaidAccessEntity>? resourceAccessList,
    bool clearError = false,
    bool clearCheckoutSession = false,
    bool clearCurrentPricing = false,
  }) {
    return PaymentState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      currentPricing: clearCurrentPricing ? null : (currentPricing ?? this.currentPricing),
      checkoutSession: clearCheckoutSession ? null : (checkoutSession ?? this.checkoutSession),
      myAccessList: myAccessList ?? this.myAccessList,
      resourceAccessList: resourceAccessList ?? this.resourceAccessList,
    );
  }
}

// ─── Notifier ───

class PaymentNotifier extends StateNotifier<PaymentState> {
  final SetPricingUseCase _setPricing;
  final DeactivatePricingUseCase _deactivatePricing;
  final GetPricingUseCase _getPricing;
  final CreateCheckoutSessionUseCase _createCheckoutSession;
  final GrantAccessUseCase _grantAccess;
  final RevokeAccessUseCase _revokeAccess;
  final VerifySessionUseCase _verifySession;
  final GetMyAccessListUseCase _getMyAccessList;
  final GetResourceAccessListUseCase _getResourceAccessList;

  PaymentNotifier({
    required SetPricingUseCase setPricing,
    required DeactivatePricingUseCase deactivatePricing,
    required GetPricingUseCase getPricing,
    required CreateCheckoutSessionUseCase createCheckoutSession,
    required GrantAccessUseCase grantAccess,
    required RevokeAccessUseCase revokeAccess,
    required VerifySessionUseCase verifySession,
    required GetMyAccessListUseCase getMyAccessList,
    required GetResourceAccessListUseCase getResourceAccessList,
  })  : _setPricing = setPricing,
        _deactivatePricing = deactivatePricing,
        _getPricing = getPricing,
        _createCheckoutSession = createCheckoutSession,
        _grantAccess = grantAccess,
        _revokeAccess = revokeAccess,
        _verifySession = verifySession,
        _getMyAccessList = getMyAccessList,
        _getResourceAccessList = getResourceAccessList,
        super(const PaymentState());

  // ── Fiyatlandırma ──

  Future<PricingEntity?> setPricing(SetPricingRequest request) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _setPricing(request);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (pricing) {
        state = state.copyWith(isLoading: false, currentPricing: pricing);
        return pricing;
      },
    );
  }

  Future<bool> deactivatePricing(PaidResourceType type, String resourceId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _deactivatePricing(
        DeactivatePricingParams(type: type, resourceId: resourceId));
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(isLoading: false, clearCurrentPricing: true);
        return success;
      },
    );
  }

  Future<void> fetchPricing(PaidResourceType type, String resourceId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getPricing(
        GetPricingParams(type: type, resourceId: resourceId));
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (pricing) => state = state.copyWith(
          isLoading: false,
          currentPricing: pricing,
          clearCurrentPricing: pricing == null),
    );
  }

  // ── Satın Alma ──

  Future<CheckoutSessionEntity?> createCheckoutSession(
      PaidResourceType type, String resourceId, String successUrl, String cancelUrl) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _createCheckoutSession(CreateCheckoutSessionParams(
      type: type,
      resourceId: resourceId,
      successUrl: successUrl,
      cancelUrl: cancelUrl,
    ));
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (session) {
        state = state.copyWith(isLoading: false, checkoutSession: session);
        return session;
      },
    );
  }

  Future<bool> verifySession(String sessionId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _verifySession(sessionId);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(
            isLoading: false, clearCheckoutSession: true);
        return success;
      },
    );
  }

  // ── Erişim Yönetimi ──

  Future<bool> grantAccess(GrantAccessRequest request) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _grantAccess(request);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (success) {
        state = state.copyWith(isLoading: false);
        return success;
      },
    );
  }

  Future<bool> revokeAccess(String accessId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _revokeAccess(accessId);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (success) {
        if (success) {
          state = state.copyWith(
            isLoading: false,
            resourceAccessList: state.resourceAccessList
                .where((a) => a.id != accessId)
                .toList(),
          );
        } else {
          state = state.copyWith(isLoading: false);
        }
        return success;
      },
    );
  }

  // ── Listeleme ──

  Future<void> fetchMyAccessList() async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getMyAccessList(NoParams());
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (list) => state = state.copyWith(isLoading: false, myAccessList: list),
    );
  }

  Future<void> fetchResourceAccessList(
      PaidResourceType type, String resourceId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await _getResourceAccessList(
        GetResourceAccessListParams(type: type, resourceId: resourceId));
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (list) => state = state.copyWith(isLoading: false, resourceAccessList: list),
    );
  }

  void clearError() => state = state.copyWith(clearError: true);
  void clearCheckoutSession() => state = state.copyWith(clearCheckoutSession: true);
  void clearPricing() => state = state.copyWith(clearCurrentPricing: true);
}

// ─── Main Provider ───

final paymentProvider =
    StateNotifierProvider<PaymentNotifier, PaymentState>((ref) {
  return PaymentNotifier(
    setPricing: ref.read(setPricingUseCaseProvider),
    deactivatePricing: ref.read(deactivatePricingUseCaseProvider),
    getPricing: ref.read(getPricingUseCaseProvider),
    createCheckoutSession: ref.read(createCheckoutSessionUseCaseProvider),
    grantAccess: ref.read(grantAccessUseCaseProvider),
    revokeAccess: ref.read(revokeAccessUseCaseProvider),
    verifySession: ref.read(verifySessionUseCaseProvider),
    getMyAccessList: ref.read(getMyAccessListUseCaseProvider),
    getResourceAccessList: ref.read(getResourceAccessListUseCaseProvider),
  );
});
