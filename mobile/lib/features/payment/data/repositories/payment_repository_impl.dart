import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/network/interceptors/error_interceptor.dart';
import '../../domain/entities/checkout_session_entity.dart';
import '../../domain/entities/paid_access_entity.dart';
import '../../domain/entities/pricing_entity.dart';
import '../../domain/models/grant_access_request.dart';
import '../../domain/models/set_pricing_request.dart';
import '../../domain/repositories/i_payment_repository.dart';
import '../datasources/payment_remote_data_source.dart';

class PaymentRepositoryImpl implements IPaymentRepository {
  final PaymentRemoteDataSource _remoteDataSource;

  PaymentRepositoryImpl({required PaymentRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  Failure _handleError(Object e) {
    if (e is DioException && e.error is ApiException) {
      return ServerFailure((e.error as ApiException).message);
    }
    return ServerFailure(e.toString());
  }

  @override
  Future<Either<Failure, PricingEntity>> setPricing(SetPricingRequest request) async {
    try {
      final model = await _remoteDataSource.setPricing(request);
      return Right(model.toEntity());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> deactivatePricing(
      PaidResourceType type, String resourceId) async {
    try {
      final result = await _remoteDataSource.deactivatePricing(type, resourceId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, PricingEntity?>> getPricing(
      PaidResourceType type, String resourceId) async {
    try {
      final model = await _remoteDataSource.getPricing(type, resourceId);
      return Right(model?.toEntity());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, CheckoutSessionEntity>> createCheckoutSession(
      PaidResourceType type, String resourceId, String successUrl, String cancelUrl) async {
    try {
      final model = await _remoteDataSource.createCheckoutSession(
          type, resourceId, successUrl, cancelUrl);
      return Right(model.toEntity());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> grantAccess(GrantAccessRequest request) async {
    try {
      final result = await _remoteDataSource.grantAccess(request);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> revokeAccess(String accessId) async {
    try {
      final result = await _remoteDataSource.revokeAccess(accessId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> verifySession(String sessionId) async {
    try {
      final result = await _remoteDataSource.verifySession(sessionId);
      return Right(result);
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<PaidAccessEntity>>> getMyAccessList() async {
    try {
      final models = await _remoteDataSource.getMyAccessList();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }

  @override
  Future<Either<Failure, List<PaidAccessEntity>>> getResourceAccessList(
      PaidResourceType type, String resourceId) async {
    try {
      final models = await _remoteDataSource.getResourceAccessList(type, resourceId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(_handleError(e));
    }
  }
}
