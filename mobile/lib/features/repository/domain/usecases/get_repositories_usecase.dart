import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/repository_entity.dart';
import '../repositories/i_repository_repository.dart';

class GetRepositoriesUseCase implements UseCase<List<RepositoryEntity>, NoParams> {
  final IRepositoryRepository _repository;

  GetRepositoriesUseCase(this._repository);

  @override
  Future<Either<Failure, List<RepositoryEntity>>> call(NoParams params) {
    return _repository.getRepositories();
  }
}
