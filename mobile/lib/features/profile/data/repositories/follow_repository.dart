import 'package:dio/dio.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';

class FollowRepository {
  final Dio _dio;

  FollowRepository() : _dio = DioClient.instance.dio;

  Future<Map<String, dynamic>> follow(String userId) async {
    final response = await _dio.post(ApiEndpoints.follow(userId));
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return Map<String, dynamic>.from(json['data'] as Map);
    }
    return {};
  }

  Future<Map<String, dynamic>> unfollow(String userId) async {
    final response = await _dio.delete(ApiEndpoints.unfollow(userId));
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return Map<String, dynamic>.from(json['data'] as Map);
    }
    return {};
  }

  Future<Map<String, dynamic>> getFollowStatus(String userId) async {
    final response = await _dio.get(ApiEndpoints.followStatus(userId));
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return Map<String, dynamic>.from(json['data'] as Map);
    }
    return {};
  }

  Future<List<Map<String, dynamic>>> getFollowers(String userId) async {
    final response = await _dio.get(ApiEndpoints.followers(userId));
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return (json['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getFollowing(String userId) async {
    final response = await _dio.get(ApiEndpoints.following(userId));
    final json = response.data as Map<String, dynamic>;
    if (json.containsKey('data') && json['data'] != null) {
      return (json['data'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }
}








