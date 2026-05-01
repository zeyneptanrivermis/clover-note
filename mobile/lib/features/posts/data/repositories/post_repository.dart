import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../models/post_model.dart';

class PostRepository {
  final _dio = DioClient.instance.dio;

  // ── Posts ─────────────────────────────────────────────────────────────────

  Future<PostModel?> createPost({
    required String title,
    String? content,
    String? linkedNoteId,
    String? communityId,
    int postType = 0,
    Map<String, dynamic>? poll,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.posts, data: {
        'title': title,
        if (content != null) 'content': content,
        if (linkedNoteId != null) 'linkedNoteId': linkedNoteId,
        if (communityId != null) 'communityId': communityId,
        'postType': postType,
        if (poll != null) 'poll': poll,
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map && response.data['data'] != null
            ? response.data['data'] as Map<String, dynamic>
            : response.data as Map<String, dynamic>?;
        return data != null ? PostModel.fromJson(data) : null;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<PostModel?> getPostById(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.postById(id));
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data'] as Map<String, dynamic>
          : response.data as Map<String, dynamic>?;
      return data != null ? PostModel.fromJson(data) : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> updatePost(String id, {String? title, String? content}) async {
    try {
      final response = await _dio.put(ApiEndpoints.postById(id), data: {
        if (title != null) 'title': title,
        if (content != null) 'content': content,
      });
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePost(String id) async {
    try {
      final response = await _dio.delete(ApiEndpoints.postById(id));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<PostModel>> getCommunityPosts(
    String communityId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.communityPosts(communityId),
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return _parseList(response.data);
    } catch (_) {
      return [];
    }
  }

  Future<List<PostModel>> getUserPosts(
    String userId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.userPosts(userId),
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return _parseList(response.data);
    } catch (_) {
      return [];
    }
  }

  Future<bool> toggleLike(String id) async {
    try {
      final response = await _dio.post(ApiEndpoints.likePost(id));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> pinPost(String id) async {
    try {
      final response = await _dio.put(ApiEndpoints.pinPost(id));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unpinPost(String id) async {
    try {
      final response = await _dio.delete(ApiEndpoints.pinPost(id));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── Comments ──────────────────────────────────────────────────────────────

  Future<List<PostCommentModel>> getComments(String postId) async {
    try {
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
      return items
          .whereType<Map<String, dynamic>>()
          .map(PostCommentModel.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<PostCommentModel?> addComment(
    String postId,
    String content, {
    String? parentCommentId,
  }) async {
    try {
      final response = await _dio.post(ApiEndpoints.postComments(postId), data: {
        'content': content,
        if (parentCommentId != null) 'parentCommentId': parentCommentId,
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map && response.data['data'] != null
            ? response.data['data'] as Map<String, dynamic>
            : response.data as Map<String, dynamic>?;
        return data != null ? PostCommentModel.fromJson(data) : null;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> deleteComment(String commentId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.deletePostComment(commentId));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> toggleCommentLike(String commentId) async {
    try {
      final response = await _dio.post(ApiEndpoints.likePostComment(commentId));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── Polls ─────────────────────────────────────────────────────────────────

  Future<PostModel?> createPoll({
    required String title,
    String? communityId,
    required String question,
    required bool isMultipleChoice,
    DateTime? endsAt,
    required List<String> options,
  }) async {
    return createPost(
      title: title,
      communityId: communityId,
      postType: 1,
      poll: {
        'question': question,
        'isMultipleChoice': isMultipleChoice,
        if (endsAt != null) 'endsAt': endsAt.toUtc().toIso8601String(),
        'options': options,
      },
    );
  }

  Future<PostModel?> getPollById(String postId) async {
    try {
      final response = await _dio.get(ApiEndpoints.pollById(postId));
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data'] as Map<String, dynamic>
          : response.data as Map<String, dynamic>?;
      return data != null ? PostModel.fromJson(data) : null;
    } catch (_) {
      return null;
    }
  }

  Future<List<PostModel>> getCommunityPolls(
    String communityId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.communityPolls(communityId),
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return _parseList(response.data);
    } catch (_) {
      return [];
    }
  }

  Future<List<PostModel>> getUserPolls(
    String userId, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.userPolls(userId),
        queryParameters: {'pageNumber': pageNumber, 'pageSize': pageSize},
      );
      return _parseList(response.data);
    } catch (_) {
      return [];
    }
  }

  Future<bool> voteOnPoll(String postId, List<String> optionIds) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.voteOnPoll(postId),
        data: {'optionIds': optionIds},
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> voteOnPost(String postId, List<String> optionIds) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.voteOnPost(postId),
        data: {'optionIds': optionIds},
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> closePoll(String postId) async {
    try {
      final response = await _dio.put(ApiEndpoints.closePoll(postId));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deletePoll(String postId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.deletePoll(postId));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  List<PostModel> _parseList(dynamic data) {
    List<dynamic> items;
    if (data is Map<String, dynamic> && data['data'] != null) {
      items = data['data'] as List<dynamic>;
    } else if (data is List) {
      items = data;
    } else {
      return [];
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(PostModel.fromJson)
        .toList();
  }
}
