import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post_entity.dart';
import '../repositories/i_post_repository.dart';

class GetPostCommentsUseCase implements UseCase<List<PostCommentEntity>, String> {
  final IPostRepository repository;
  GetPostCommentsUseCase(this.repository);

  @override
  Future<Either<Failure, List<PostCommentEntity>>> call(String params) =>
      repository.getComments(params);
}
