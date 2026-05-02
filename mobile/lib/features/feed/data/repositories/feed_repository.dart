import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../models/feed_response.dart';

class FeedRepository {
  final _dio = DioClient.instance.dio;

  Future<FeedResponse> getFollowingFeed({
    String? cursor,
    int pageSize = 15,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.feedFollowing(cursor: cursor, pageSize: pageSize),
      );
      return FeedResponse.fromJson(response.data);
    } catch (e) {
      print('FeedRepository Error (Following): $e');
      return FeedResponse(notes: [], posts: []);
    }
  }

  Future<FeedResponse> getTrendingFeed({int page = 1, int pageSize = 20}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.feedTrending,
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      return FeedResponse.fromJson(response.data);
    } catch (e) {
      print('FeedRepository Error (Trending): $e');
      return FeedResponse(notes: [], posts: []);
    }
  }

  Future<FeedResponse> getForYouFeed({int page = 1, int pageSize = 20}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.feedForYou,
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      return FeedResponse.fromJson(response.data);
    } catch (e) {
      print('FeedRepository Error (ForYou): $e');
      return FeedResponse(notes: [], posts: []);
    }
  }

  Future<FeedResponse> getCommunityFeed({int page = 1, int pageSize = 20}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.feedCommunity,
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      return FeedResponse.fromJson(response.data);
    } catch (e) {
      print('FeedRepository Error (Community): $e');
      return FeedResponse(notes: [], posts: []);
    }
  }
}
