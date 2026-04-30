import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post_entity.dart';
import '../models/create_post_request.dart';
import '../repositories/i_post_repository.dart';

class GetCommunityPostsUseCase implements UseCase<List<PostEntity>, GetPagedPostsParams> {
  final IPostRepository repository;
  GetCommunityPostsUseCase(this.repository);

  @override
  Future<Either<Failure, List<PostEntity>>> call(GetPagedPostsParams params) =>
      repository.getCommunityPosts(params);
}
