import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../repositories/i_payment_repository.dart';

class RevokeAccessUseCase implements UseCase<bool, String> {
  final IPaymentRepository _repository;
  RevokeAccessUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(String accessId) =>
      _repository.revokeAccess(accessId);
}
