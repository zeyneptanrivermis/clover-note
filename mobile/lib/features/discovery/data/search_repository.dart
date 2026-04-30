import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/community/data/models/community_model.dart';

class GlobalSearchResult {
  final List<UserSearchResult> users;
  final List<CommunityModel> communities;
  final List<NoteListItem> notes;

  GlobalSearchResult({
    required this.users,
    required this.communities,
    required this.notes,
  });

  factory GlobalSearchResult.empty() => GlobalSearchResult(users: [], communities: [], notes: []);
}

class SearchRepository {
  final _dio = DioClient.instance.dio;

  Future<GlobalSearchResult> globalSearch(String query) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.globalSearch,
        queryParameters: {'query': query},
      );
      final data = response.data is Map && response.data['data'] != null
          ? response.data['data'] as Map<String, dynamic>
          : response.data as Map<String, dynamic>? ?? {};

      return GlobalSearchResult(
        users: (data['users'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((e) => UserSearchResult.fromJson(e))
            .toList(),
        communities: (data['communities'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((e) => CommunityModel.fromJson(e))
            .toList(),
        notes: (data['notes'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map((e) => NoteListItem.fromJson(e))
            .toList(),
      );
    } catch (_) {
      return GlobalSearchResult.empty();
    }
  }

  Future<List<NoteListItem>> searchNotes(
    String query, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchNotes,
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
          .whereType<Map<String, dynamic>>()
          .map((e) => NoteListItem.fromJson(e))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<CommunityModel>> searchCommunities(
    String query, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchCommunities,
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
          .whereType<Map<String, dynamic>>()
          .map((e) => CommunityModel.fromJson(e))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
