import 'package:dartz/dartz.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import 'package:mobile/core/error/failures.dart';
import '../entities/paid_access_entity.dart';
import '../repositories/i_payment_repository.dart';

class GetResourceAccessListParams {
  final PaidResourceType type;
  final String resourceId;
  const GetResourceAccessListParams({required this.type, required this.resourceId});
}

class GetResourceAccessListUseCase {
  final IPaymentRepository _repository;
  GetResourceAccessListUseCase(this._repository);

  Future<Either<Failure, List<PaidAccessEntity>>> call(
          GetResourceAccessListParams params) =>
      _repository.getResourceAccessList(params.type, params.resourceId);
}
