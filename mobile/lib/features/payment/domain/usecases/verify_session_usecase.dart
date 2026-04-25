import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../repositories/i_payment_repository.dart';

class VerifySessionUseCase implements UseCase<bool, String> {
  final IPaymentRepository _repository;
  VerifySessionUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(String sessionId) =>
      _repository.verifySession(sessionId);
}
