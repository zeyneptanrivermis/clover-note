import 'package:dartz/dartz.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/error/failures.dart';
import '../entities/checkout_session_entity.dart';
import '../entities/paid_access_entity.dart';
import '../entities/pricing_entity.dart';
import '../models/grant_access_request.dart';
import '../models/set_pricing_request.dart';

abstract class IPaymentRepository {
  Future<Either<Failure, PricingEntity>> setPricing(SetPricingRequest request);
  Future<Either<Failure, bool>> deactivatePricing(PaidResourceType type, String resourceId);
  Future<Either<Failure, PricingEntity?>> getPricing(PaidResourceType type, String resourceId);
  Future<Either<Failure, CheckoutSessionEntity>> createCheckoutSession(
      PaidResourceType type, String resourceId, String successUrl, String cancelUrl);
  Future<Either<Failure, bool>> grantAccess(GrantAccessRequest request);
  Future<Either<Failure, bool>> revokeAccess(String accessId);
  Future<Either<Failure, bool>> verifySession(String sessionId);
  Future<Either<Failure, List<PaidAccessEntity>>> getMyAccessList();
  Future<Either<Failure, List<PaidAccessEntity>>> getResourceAccessList(
      PaidResourceType type, String resourceId);
}
