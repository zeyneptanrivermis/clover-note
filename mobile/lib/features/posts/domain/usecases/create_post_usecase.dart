import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post_entity.dart';
import '../models/create_post_request.dart';
import '../repositories/i_post_repository.dart';

class CreatePostUseCase implements UseCase<PostEntity?, CreatePostRequest> {
  final IPostRepository repository;
  CreatePostUseCase(this.repository);

  @override
  Future<Either<Failure, PostEntity?>> call(CreatePostRequest params) =>
      repository.createPost(params);
}
