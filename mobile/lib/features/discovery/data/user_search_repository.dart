import '../../../core/network/dio_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/models/user_search_result.dart';

class UserSearchRepository {
  final _dio = DioClient.instance.dio;

  Future<List<UserSearchResult>> searchUsers(String query, {int page = 1, int pageSize = 10}) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchUsers,
        queryParameters: {
          'query': query,
          'pageNumber': page,
          'pageSize': pageSize,
        },
      );

      if (response.data != null && response.data['data'] != null) {
        final List<dynamic> data = response.data['data'];
        return data.map((json) => UserSearchResult.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}
