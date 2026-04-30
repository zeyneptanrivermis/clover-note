import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';

class FeedRepository {
  final _dio = DioClient.instance.dio;

  Future<List<NoteListItem>> getFollowingFeed({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.feedFollowing(page: page, pageSize: pageSize),
      );
      return _parseItems(response.data);
    } catch (e) {
      return [];
    }
  }

  Future<List<NoteListItem>> getTrendingFeed() async {
    try {
      final response = await _dio.get(ApiEndpoints.feedTrending);
      return _parseItems(response.data);
    } catch (e) {
      return [];
    }
  }

  Future<List<NoteListItem>> getForYouFeed() async {
    try {
      final response = await _dio.get(ApiEndpoints.feedForYou);
      return _parseItems(response.data);
    } catch (e) {
      return [];
    }
  }

  List<NoteListItem> _parseItems(dynamic data) {
    List<dynamic> items;
    if (data is Map<String, dynamic> && data['data'] != null) {
      final d = data['data'];
      if (d is Map<String, dynamic> && d['items'] != null) {
        items = d['items'] as List<dynamic>;
      } else if (d is List) {
        items = d;
      } else {
        return [];
      }
    } else if (data is List) {
      items = data;
    } else {
      return [];
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(NoteListItem.fromJson)
        .toList();
  }
}
