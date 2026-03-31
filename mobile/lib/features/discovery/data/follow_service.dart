import '../../../core/network/dio_client.dart';
import '../../../core/network/api_endpoints.dart';

class FollowService {
  final _dio = DioClient.instance.dio;

  Future<void> followUser(String userId) async {
    try {
      await _dio.post(ApiEndpoints.follow(userId));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> unfollowUser(String userId) async {
    try {
      await _dio.delete(ApiEndpoints.unfollow(userId));
    } catch (e) {
      rethrow;
    }
  }
}
