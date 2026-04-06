import 'package:dio/dio.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/models/user_search_result.dart';
import '../repositories/user_repository.dart';

class UserRepositoryImpl implements UserRepository {
  final Dio _dio;

  UserRepositoryImpl() : _dio = DioClient.instance.dio;

  @override
  Future<List<UserSearchResult>> searchUsers(
    String query, {
    int pageNumber = 1,
    int pageSize = 10,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchUsers,
        queryParameters: {
          'query': query,
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
      );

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
          .map((e) => UserSearchResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching users: $e');
      return [];
    }
  }
}
