import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_repository_repository.dart';

class UpdateMemberRoleParams {
  final String repositoryId;
  final String userId;
  final int newRole;

  UpdateMemberRoleParams({
    required this.repositoryId,
    required this.userId,
    required this.newRole,
  });
}

class UpdateMemberRoleUseCase implements UseCase<bool, UpdateMemberRoleParams> {
  final IRepositoryRepository _repository;

  UpdateMemberRoleUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(UpdateMemberRoleParams params) {
    return _repository.updateMemberRole(params.repositoryId, params.userId, params.newRole);
  }
}
