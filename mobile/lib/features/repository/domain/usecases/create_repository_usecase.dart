import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/repository_entity.dart';
import '../models/create_repository_request.dart';
import '../repositories/i_repository_repository.dart';

class CreateRepositoryUseCase implements UseCase<RepositoryEntity, CreateRepositoryRequest> {
  final IRepositoryRepository _repository;

  CreateRepositoryUseCase(this._repository);

  @override
  Future<Either<Failure, RepositoryEntity>> call(CreateRepositoryRequest params) {
    return _repository.createRepository(params);
  }
}
