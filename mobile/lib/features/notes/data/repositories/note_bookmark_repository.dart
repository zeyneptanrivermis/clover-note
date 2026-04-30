import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../../domain/repositories/i_bookmark_repository.dart';
import '../models/note_list_item.dart';

class NoteBookmarkRepository implements IBookmarkRepository {
  final _dio = DioClient.instance.dio;

  @override
  Future<Either<Failure, bool>> bookmarkNote(String noteId) async {
    try {
      final response = await _dio.post(ApiEndpoints.bookmarkNote(noteId));
      return Right(response.statusCode == 200 || response.statusCode == 201);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> removeBookmark(String noteId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.removeBookmark(noteId));
      return Right(response.statusCode == 200);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> isBookmarked(String noteId) async {
    try {
      final response = await _dio.get(ApiEndpoints.isNoteBookmarked(noteId));
      final data = response.data;
      bool result = false;
      if (data is Map) result = data['data'] as bool? ?? data['isBookmarked'] as bool? ?? false;
      if (data is bool) result = data;
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteListItem>>> getMyBookmarks() async {
    try {
      final response = await _dio.get(ApiEndpoints.myBookmarks);
      final data = response.data;
      List<dynamic> items;
      if (data is Map<String, dynamic> && data['data'] != null) {
        items = data['data'] as List<dynamic>;
      } else if (data is List) {
        items = data;
      } else {
        return const Right([]);
      }
      return Right(items
          .whereType<Map<String, dynamic>>()
          .map(NoteListItem.fromJson)
          .toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getBookmarkCount(String noteId) async {
    try {
      final response = await _dio.get(ApiEndpoints.noteBookmarkCount(noteId));
      final data = response.data;
      int count = 0;
      if (data is Map) count = data['data'] as int? ?? data['count'] as int? ?? 0;
      if (data is int) count = data;
      return Right(count);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
