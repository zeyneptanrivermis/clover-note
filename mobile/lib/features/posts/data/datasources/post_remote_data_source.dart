import 'package:dio/dio.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import '../models/post_model.dart';
import '../../domain/models/create_post_request.dart';

abstract class PostRemoteDataSource {
  Future<PostModel?> createPost(CreatePostRequest request);
  Future<PostModel?> getPostById(String id);
  Future<bool> updatePost(UpdatePostParams params);
  Future<bool> deletePost(String id);
  Future<List<PostModel>> getCommunityPosts(GetPagedPostsParams params);
  Future<List<PostModel>> getUserPosts(GetPagedPostsParams params);
  Future<bool> toggleLike(String id);
  Future<bool> pinPost(String id);
  Future<bool> unpinPost(String id);
  Future<List<PostCommentModel>> getComments(String postId);
  Future<PostCommentModel?> addComment(AddCommentParams params);
  Future<bool> deleteComment(String commentId);
  Future<bool> toggleCommentLike(String commentId);
  Future<bool> voteOnPoll(VotePollParams params);
  Future<bool> closePoll(String postId);
  Future<bool> deletePoll(String postId);
  Future<bool> recordView(String postId);
}

class PostRemoteDataSourceImpl implements PostRemoteDataSource {
  final Dio _dio;

  PostRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  @override
  Future<PostModel?> createPost(CreatePostRequest request) async {
    final response = await _dio.post(ApiEndpoints.posts, data: request.toJson());
    final data = _extractData(response.data);
    return data != null ? PostModel.fromJson(data) : null;
  }

  @override
  Future<PostModel?> getPostById(String id) async {
    final response = await _dio.get(ApiEndpoints.postById(id));
    final data = _extractData(response.data);
    return data != null ? PostModel.fromJson(data) : null;
  }

  @override
  Future<bool> updatePost(UpdatePostParams params) async {
    final response = await _dio.put(
      ApiEndpoints.postById(params.id),
      data: params.request.toJson(),
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> deletePost(String id) async {
    final response = await _dio.delete(ApiEndpoints.postById(id));
    return response.statusCode == 200;
  }

  @override
  Future<List<PostModel>> getCommunityPosts(GetPagedPostsParams params) async {
    final response = await _dio.get(
      ApiEndpoints.communityPosts(params.id),
      queryParameters: {'pageNumber': params.pageNumber, 'pageSize': params.pageSize},
    );
    return _parseList(response.data);
  }

  @override
  Future<List<PostModel>> getUserPosts(GetPagedPostsParams params) async {
    final response = await _dio.get(
      ApiEndpoints.userPosts(params.id),
      queryParameters: {'pageNumber': params.pageNumber, 'pageSize': params.pageSize},
    );
    return _parseList(response.data);
  }

  @override
  Future<bool> toggleLike(String id) async {
    final response = await _dio.post(ApiEndpoints.likePost(id));
    return response.statusCode == 200;
  }

  @override
  Future<bool> pinPost(String id) async {
    final response = await _dio.put(ApiEndpoints.pinPost(id));
    return response.statusCode == 200;
  }

  @override
  Future<bool> unpinPost(String id) async {
    final response = await _dio.delete(ApiEndpoints.pinPost(id));
    return response.statusCode == 200;
  }

  @override
  Future<List<PostCommentModel>> getComments(String postId) async {
    final response = await _dio.get(ApiEndpoints.postComments(postId));
    final data = response.data;
    List<dynamic> items;
    if (data is Map<String, dynamic> && data['data'] != null) {
      items = data['data'] as List<dynamic>;
    } else if (data is List) {
      items = data;
    } else {
      return [];
    }
    return items.whereType<Map<String, dynamic>>().map(PostCommentModel.fromJson).toList();
  }

  @override
  Future<PostCommentModel?> addComment(AddCommentParams params) async {
    final response = await _dio.post(
      ApiEndpoints.postComments(params.postId),
      data: {
        'content': params.content,
        if (params.parentCommentId != null) 'parentCommentId': params.parentCommentId,
      },
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = _extractData(response.data);
      return data != null ? PostCommentModel.fromJson(data) : null;
    }
    return null;
  }

  @override
  Future<bool> deleteComment(String commentId) async {
    final response = await _dio.delete(ApiEndpoints.deletePostComment(commentId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> toggleCommentLike(String commentId) async {
    final response = await _dio.post(ApiEndpoints.likePostComment(commentId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> voteOnPoll(VotePollParams params) async {
    final response = await _dio.post(
      ApiEndpoints.voteOnPoll(params.postId),
      data: {'optionIds': params.optionIds},
    );
    return response.statusCode == 200;
  }

  @override
  Future<bool> closePoll(String postId) async {
    final response = await _dio.put(ApiEndpoints.closePoll(postId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> deletePoll(String postId) async {
    final response = await _dio.delete(ApiEndpoints.deletePoll(postId));
    return response.statusCode == 200;
  }

  @override
  Future<bool> recordView(String postId) async {
    final response = await _dio.post(ApiEndpoints.viewPost(postId));
    return response.statusCode == 200;
  }

  Map<String, dynamic>? _extractData(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return raw['data'] as Map<String, dynamic>? ?? raw;
    }
    return null;
  }

  List<PostModel> _parseList(dynamic raw) {
    List<dynamic> items;
    if (raw is Map<String, dynamic> && raw['data'] != null) {
      items = raw['data'] as List<dynamic>;
    } else if (raw is List) {
      items = raw;
    } else {
      return [];
    }
    return items.whereType<Map<String, dynamic>>().map(PostModel.fromJson).toList();
  }
}
