import 'package:dartz/dartz.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/error/failures.dart';
import '../entities/checkout_session_entity.dart';
import '../repositories/i_payment_repository.dart';

class CreateCheckoutSessionParams {
  final PaidResourceType type;
  final String resourceId;
  final String successUrl;
  final String cancelUrl;

  const CreateCheckoutSessionParams({
    required this.type,
    required this.resourceId,
    required this.successUrl,
    required this.cancelUrl,
  });
}

class CreateCheckoutSessionUseCase {
  final IPaymentRepository _repository;
  CreateCheckoutSessionUseCase(this._repository);

  Future<Either<Failure, CheckoutSessionEntity>> call(
          CreateCheckoutSessionParams params) =>
      _repository.createCheckoutSession(
          params.type, params.resourceId, params.successUrl, params.cancelUrl);
}
