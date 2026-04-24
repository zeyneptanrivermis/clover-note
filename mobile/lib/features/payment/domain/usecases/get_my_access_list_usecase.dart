import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import '../entities/paid_access_entity.dart';
import '../repositories/i_payment_repository.dart';

class GetMyAccessListUseCase implements UseCase<List<PaidAccessEntity>, NoParams> {
  final IPaymentRepository _repository;
  GetMyAccessListUseCase(this._repository);

  @override
  Future<Either<Failure, List<PaidAccessEntity>>> call(NoParams params) =>
      _repository.getMyAccessList();
}
