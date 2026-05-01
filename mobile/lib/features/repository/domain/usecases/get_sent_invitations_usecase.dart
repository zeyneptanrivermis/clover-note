import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/invitation_entity.dart';
import '../repositories/i_repository_repository.dart';

class GetSentInvitationsUseCase implements UseCase<List<InvitationEntity>, NoParams> {
  final IRepositoryRepository _repository;

  GetSentInvitationsUseCase(this._repository);

  @override
  Future<Either<Failure, List<InvitationEntity>>> call(NoParams params) {
    return _repository.getSentInvitations();
  }
}
