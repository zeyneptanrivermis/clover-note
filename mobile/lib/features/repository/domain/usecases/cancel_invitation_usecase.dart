import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_repository_repository.dart';

class CancelInvitationUseCase implements UseCase<bool, String> {
  final IRepositoryRepository _repository;

  CancelInvitationUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(String params) {
    return _repository.cancelInvitation(params);
  }
}
