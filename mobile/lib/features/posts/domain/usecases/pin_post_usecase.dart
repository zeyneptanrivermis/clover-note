import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_post_repository.dart';

class PinPostUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  PinPostUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) => repository.pinPost(params);
}

class UnpinPostUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  UnpinPostUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) => repository.unpinPost(params);
}
