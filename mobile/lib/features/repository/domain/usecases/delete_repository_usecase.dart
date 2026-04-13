import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_repository_repository.dart';

class DeleteRepositoryUseCase implements UseCase<bool, String> {
  final IRepositoryRepository _repository;

  DeleteRepositoryUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(String repositoryId) {
    return _repository.deleteRepository(repositoryId);
  }
}
