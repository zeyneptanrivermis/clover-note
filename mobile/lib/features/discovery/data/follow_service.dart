import '../../../core/network/network.dart';
import '../../../core/models/user_search_result.dart';
import '../../../core/models/follow_status_model.dart';

class FollowService {
  final _dio = DioClient.instance.dio;

  Future<FollowStatusModel?> followUser(String userId) async {
    try {
      final response = await _dio.post(ApiEndpoints.follow(userId));
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return FollowStatusModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<FollowStatusModel?> unfollowUser(String userId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.unfollow(userId));
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return FollowStatusModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<FollowStatusModel?> removeFollower(String userId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.removeFollower(userId));
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return FollowStatusModel.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<UserSearchResult>> getFollowers(String userId) async {
    try {
      final response = await _dio.get(ApiEndpoints.followers(userId));
      final data = response.data;

      if (data is Map<String, dynamic> && data.containsKey('data') && data['data'] != null) {
        return (data['data'] as List)
            .map((e) => UserSearchResult.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        return data
            .map((e) => UserSearchResult.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<UserSearchResult>> getFollowing(String userId) async {
    try {
      final response = await _dio.get(ApiEndpoints.following(userId));
      final data = response.data;

      if (data is Map<String, dynamic> && data.containsKey('data') && data['data'] != null) {
        return (data['data'] as List)
            .map((e) => UserSearchResult.fromJson(e as Map<String, dynamic>))
            .toList();
      } else if (data is List) {
        return data
            .map((e) => UserSearchResult.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getFollowers(String userId) async {
    try {
      final response = await _dio.get(ApiEndpoints.followers(userId));
      final data = response.data;
      if (data is Map && data['data'] != null) return data['data'] as List<dynamic>;
      if (data is List) return data;
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<List<dynamic>> getFollowing(String userId) async {
    try {
      final response = await _dio.get(ApiEndpoints.following(userId));
      final data = response.data;
      if (data is Map && data['data'] != null) return data['data'] as List<dynamic>;
      if (data is List) return data;
      return [];
    } catch (e) {
      return [];
    }
  }
}








