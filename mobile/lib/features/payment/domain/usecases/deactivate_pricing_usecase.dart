import 'package:dartz/dartz.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/error/failures.dart';
import '../repositories/i_payment_repository.dart';

class DeactivatePricingParams {
  final PaidResourceType type;
  final String resourceId;
  const DeactivatePricingParams({required this.type, required this.resourceId});
}

class DeactivatePricingUseCase {
  final IPaymentRepository _repository;
  DeactivatePricingUseCase(this._repository);

  Future<Either<Failure, bool>> call(DeactivatePricingParams params) =>
      _repository.deactivatePricing(params.type, params.resourceId);
}
