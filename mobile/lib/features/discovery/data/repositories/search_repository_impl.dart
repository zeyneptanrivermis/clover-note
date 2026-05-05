import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import 'package:mobile/features/community/data/models/community_model.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import '../../domain/entities/search_result_entity.dart';
import '../../domain/repositories/i_search_repository.dart';

class SearchRepositoryImpl implements ISearchRepository {
  final _dio = DioClient.instance.dio;

  @override
  Future<Either<Failure, GlobalSearchResultEntity>> globalSearch(String query) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.globalSearch,
        queryParameters: {'query': query},
      );
      final raw = response.data is Map && response.data['data'] != null
          ? response.data['data'] as Map<String, dynamic>
          : response.data as Map<String, dynamic>? ?? {};

      return Right(GlobalSearchResultEntity(
        users: ((raw['users'] ?? raw['Users']) as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(UserSearchResult.fromJson)
            .toList(),
        communities: ((raw['communities'] ?? raw['Communities']) as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(CommunityModel.fromJson)
            .toList(),
        notes: ((raw['notes'] ?? raw['Notes']) as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(NoteListItem.fromJson)
            .toList(),
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteListItem>>> searchNotes(SearchQueryParams params) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchNotes,
        queryParameters: {
          'query': params.query,
          'pageNumber': params.pageNumber,
          'pageSize': params.pageSize,
        },
      );
      return Right(_parseNotes(response.data));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<CommunityModel>>> searchCommunities(SearchQueryParams params) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.searchCommunities,
        queryParameters: {
          'query': params.query,
          'pageNumber': params.pageNumber,
          'pageSize': params.pageSize,
        },
      );
      return Right(_parseCommunities(response.data));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  List<NoteListItem> _parseNotes(dynamic data) {
    List<dynamic> items;
    if (data is Map<String, dynamic> && data['data'] != null) {
      items = data['data'] as List<dynamic>;
    } else if (data is List) {
      items = data;
    } else {
      return [];
    }
    return items.whereType<Map<String, dynamic>>().map(NoteListItem.fromJson).toList();
  }

  List<CommunityModel> _parseCommunities(dynamic data) {
    List<dynamic> items;
    if (data is Map<String, dynamic> && data['data'] != null) {
      items = data['data'] as List<dynamic>;
    } else if (data is List) {
      items = data;
    } else {
      return [];
    }
    return items.whereType<Map<String, dynamic>>().map(CommunityModel.fromJson).toList();
  }
}
