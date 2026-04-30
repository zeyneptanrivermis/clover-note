import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/create_post_request.dart';
import '../repositories/i_post_repository.dart';

class UpdatePostUseCase implements UseCase<bool, UpdatePostParams> {
  final IPostRepository repository;
  UpdatePostUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(UpdatePostParams params) =>
      repository.updatePost(params);
}
