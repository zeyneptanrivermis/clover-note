import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/post_entity.dart';
import '../repositories/i_post_repository.dart';

class GetPostByIdUseCase implements UseCase<PostEntity, String> {
  final IPostRepository repository;
  GetPostByIdUseCase(this.repository);

  @override
  Future<Either<Failure, PostEntity>> call(String params) =>
      repository.getPostById(params);
}
