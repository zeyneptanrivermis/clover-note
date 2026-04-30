import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_post_repository.dart';

class DeletePostCommentUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  DeletePostCommentUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.deleteComment(params);
}

class ToggleCommentLikeUseCase implements UseCase<bool, String> {
  final IPostRepository repository;
  ToggleCommentLikeUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.toggleCommentLike(params);
}
