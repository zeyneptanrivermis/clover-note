import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../entities/pricing_entity.dart';
import '../models/set_pricing_request.dart';
import '../repositories/i_payment_repository.dart';

class SetPricingUseCase implements UseCase<PricingEntity, SetPricingRequest> {
  final IPaymentRepository _repository;
  SetPricingUseCase(this._repository);

  @override
  Future<Either<Failure, PricingEntity>> call(SetPricingRequest params) =>
      _repository.setPricing(params);
}
