import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/create_invitation_request.dart';
import '../repositories/i_repository_repository.dart';

class SendInvitationUseCase implements UseCase<bool, CreateInvitationRequest> {
  final IRepositoryRepository _repository;

  SendInvitationUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(CreateInvitationRequest params) {
    return _repository.sendInvitation(params);
  }
}
