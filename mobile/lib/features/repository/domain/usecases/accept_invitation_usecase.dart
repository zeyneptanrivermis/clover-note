import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_repository_repository.dart';

class AcceptInvitationUseCase implements UseCase<bool, String> {
  final IRepositoryRepository _repository;

  AcceptInvitationUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(String invitationId) {
    return _repository.acceptInvitation(invitationId);
  }
}
