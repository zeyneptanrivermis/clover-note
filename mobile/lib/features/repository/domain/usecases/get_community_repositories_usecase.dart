import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/repository_entity.dart';
import '../repositories/i_repository_repository.dart';

class GetCommunityRepositoriesUseCase implements UseCase<List<RepositoryEntity>, String> {
  final IRepositoryRepository _repository;

  GetCommunityRepositoriesUseCase(this._repository);

  @override
  Future<Either<Failure, List<RepositoryEntity>>> call(String communityId) {
    return _repository.getCommunityRepositories(communityId);
  }
}
