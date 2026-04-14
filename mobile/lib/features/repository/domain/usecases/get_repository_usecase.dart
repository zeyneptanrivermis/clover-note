import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/repository_entity.dart';
import '../repositories/i_repository_repository.dart';

class GetRepositoryUseCase implements UseCase<RepositoryEntity, String> {
  final IRepositoryRepository _repository;

  GetRepositoryUseCase(this._repository);

  @override
  Future<Either<Failure, RepositoryEntity>> call(String repositoryId) {
    return _repository.getRepository(repositoryId);
  }
}
