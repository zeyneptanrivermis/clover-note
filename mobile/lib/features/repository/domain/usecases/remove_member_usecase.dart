import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_repository_repository.dart';

class RemoveMemberParams {
  final String repositoryId;
  final String userId;

  RemoveMemberParams({required this.repositoryId, required this.userId});
}

class RemoveMemberUseCase implements UseCase<bool, RemoveMemberParams> {
  final IRepositoryRepository _repository;

  RemoveMemberUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(RemoveMemberParams params) {
    return _repository.removeMember(params.repositoryId, params.userId);
  }
}
