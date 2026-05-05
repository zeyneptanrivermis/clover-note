import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/post_entity.dart';
import '../../domain/models/create_post_request.dart';
import '../../domain/repositories/i_post_repository.dart';
import '../datasources/post_remote_data_source.dart';

class PostRepositoryImpl implements IPostRepository {
  final PostRemoteDataSource _remoteDataSource;

  PostRepositoryImpl({required PostRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, PostEntity?>> createPost(CreatePostRequest request) async {
    try {
      final model = await _remoteDataSource.createPost(request);
      return Right(model?.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PostEntity>> getPostById(String id) async {
    try {
      final model = await _remoteDataSource.getPostById(id);
      if (model != null) return Right(model.toEntity());
      return const Left(ServerFailure('Post bulunamadı.'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updatePost(UpdatePostParams params) async {
    try {
      return Right(await _remoteDataSource.updatePost(params));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deletePost(String id) async {
    try {
      return Right(await _remoteDataSource.deletePost(id));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PostEntity>>> getCommunityPosts(GetPagedPostsParams params) async {
    try {
      final models = await _remoteDataSource.getCommunityPosts(params);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PostEntity>>> getUserPosts(GetPagedPostsParams params) async {
    try {
      final models = await _remoteDataSource.getUserPosts(params);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleLike(String id) async {
    try {
      return Right(await _remoteDataSource.toggleLike(id));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> pinPost(String id) async {
    try {
      return Right(await _remoteDataSource.pinPost(id));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> unpinPost(String id) async {
    try {
      return Right(await _remoteDataSource.unpinPost(id));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PostCommentEntity>>> getComments(String postId) async {
    try {
      final models = await _remoteDataSource.getComments(postId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PostCommentEntity?>> addComment(AddCommentParams params) async {
    try {
      final model = await _remoteDataSource.addComment(params);
      return Right(model?.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteComment(String commentId) async {
    try {
      return Right(await _remoteDataSource.deleteComment(commentId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleCommentLike(String commentId) async {
    try {
      return Right(await _remoteDataSource.toggleCommentLike(commentId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> voteOnPoll(VotePollParams params) async {
    try {
      return Right(await _remoteDataSource.voteOnPoll(params));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> closePoll(String postId) async {
    try {
      return Right(await _remoteDataSource.closePoll(postId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deletePoll(String postId) async {
    try {
      return Right(await _remoteDataSource.deletePoll(postId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> recordView(String postId) async {
    try {
      return Right(await _remoteDataSource.recordView(postId));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
