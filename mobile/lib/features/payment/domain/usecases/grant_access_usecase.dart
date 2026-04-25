import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../models/grant_access_request.dart';
import '../repositories/i_payment_repository.dart';

class GrantAccessUseCase implements UseCase<bool, GrantAccessRequest> {
  final IPaymentRepository _repository;
  GrantAccessUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(GrantAccessRequest params) =>
      _repository.grantAccess(params);
}
