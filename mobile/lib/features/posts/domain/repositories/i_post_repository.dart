import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/post_entity.dart';
import '../models/create_post_request.dart';

abstract class IPostRepository {
  Future<Either<Failure, PostEntity?>> createPost(CreatePostRequest request);
  Future<Either<Failure, PostEntity>> getPostById(String id);
  Future<Either<Failure, bool>> updatePost(UpdatePostParams params);
  Future<Either<Failure, bool>> deletePost(String id);
  Future<Either<Failure, List<PostEntity>>> getCommunityPosts(GetPagedPostsParams params);
  Future<Either<Failure, List<PostEntity>>> getUserPosts(GetPagedPostsParams params);
  Future<Either<Failure, bool>> toggleLike(String id);
  Future<Either<Failure, bool>> pinPost(String id);
  Future<Either<Failure, bool>> unpinPost(String id);
  Future<Either<Failure, List<PostCommentEntity>>> getComments(String postId);
  Future<Either<Failure, PostCommentEntity?>> addComment(AddCommentParams params);
  Future<Either<Failure, bool>> deleteComment(String commentId);
  Future<Either<Failure, bool>> toggleCommentLike(String commentId);
  Future<Either<Failure, bool>> voteOnPoll(VotePollParams params);
  Future<Either<Failure, bool>> closePoll(String postId);
  Future<Either<Failure, bool>> deletePoll(String postId);
  Future<Either<Failure, bool>> recordView(String postId);
}
