import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/update_repository_request.dart';
import '../repositories/i_repository_repository.dart';

class UpdateRepositoryParams {
  final String repositoryId;
  final UpdateRepositoryRequest request;

  UpdateRepositoryParams({required this.repositoryId, required this.request});
}

class UpdateRepositoryUseCase implements UseCase<bool, UpdateRepositoryParams> {
  final IRepositoryRepository _repository;

  UpdateRepositoryUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(UpdateRepositoryParams params) {
    return _repository.updateRepository(params.repositoryId, params.request);
  }
}
