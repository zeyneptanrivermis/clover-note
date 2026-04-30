import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post_entity.dart';
import '../models/create_post_request.dart';
import '../repositories/i_post_repository.dart';

class AddPostCommentUseCase implements UseCase<PostCommentEntity?, AddCommentParams> {
  final IPostRepository repository;
  AddPostCommentUseCase(this.repository);

  @override
  Future<Either<Failure, PostCommentEntity?>> call(AddCommentParams params) =>
      repository.addComment(params);
}
