import 'package:dartz/dartz.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/error/failures.dart';
import '../entities/pricing_entity.dart';
import '../repositories/i_payment_repository.dart';

class GetPricingParams {
  final PaidResourceType type;
  final String resourceId;
  const GetPricingParams({required this.type, required this.resourceId});
}

class GetPricingUseCase {
  final IPaymentRepository _repository;
  GetPricingUseCase(this._repository);

  Future<Either<Failure, PricingEntity?>> call(GetPricingParams params) =>
      _repository.getPricing(params.type, params.resourceId);
}
