import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import 'package:dio/dio.dart';
import 'package:mobile/core/network/network.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import '../../domain/models/create_note_request.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/models/update_note_request.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_remote_data_source.dart';
import '../models/note_list_item.dart';
import '../models/comment_model.dart';

class NoteRepositoryImpl implements INoteRepository {
  final NoteRemoteDataSource? _remoteDataSource;
  final _dio = DioClient.instance.dio;

  Future<List<NoteListItem>> getFollowingFeed({String? cursor}) async {
    try {
      final response = await _dio.get('Feed', queryParameters: {
        if (cursor != null) 'cursor': cursor,
      });
      final data = response.data['data'] ?? response.data;
      final items = data['items'] as List;
      return items.map((e) => NoteListItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<NoteListItem>> getTrendingFeed() async {
    try {
      final response = await _dio.get('Feed/trending');
      final data = response.data['data'] ?? response.data;
      final items = data['items'] as List;
      return items.map((e) => NoteListItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<NoteListItem>> getForYouFeed() async {
    try {
      final response = await _dio.get('Feed/for-you');
      final data = response.data['data'] ?? response.data;
      final items = data['items'] as List;
      return items.map((e) => NoteListItem.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  NoteRepositoryImpl({NoteRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, String?>> createNote(CreateNoteRequest request) async {
    try {
      final noteId = await _remoteDataSource!.createNote(request);
      return Right(noteId);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getNotes({String? repositoryId}) async {
    try {
      final models = await _remoteDataSource!.getNotes(repositoryId: repositoryId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getCommunityNotes(String communityId) async {
    try {
      final models = await _remoteDataSource!.getCommunityNotes(communityId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, NoteEntity>> getNoteById(String id) async {
    try {
      final model = await _remoteDataSource!.getNoteById(id);
      if (model != null) {
        return Right(model.toEntity());
      }
      return const Left(ServerFailure('Not bulunamadı.'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> updateNote(String id, UpdateNoteRequest request) async {
    try {
      final result = await _remoteDataSource!.updateNote(id, request);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> shareNote(String id, List<String> userIds) async {
    try {
      final result = await _remoteDataSource!.shareNote(id, userIds);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  Future<List<NoteListItem>> getNotesByRepository(String repositoryId) async {
    try {
      final response = await _dio.get(
        ApiEndpoints.repositoryNotes(repositoryId),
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
    } catch (e) {
      return [];
    }
  }

  Future<List<NoteListItem>> getMyNotes() async {
    try {
      final response = await _dio.get(ApiEndpoints.notes);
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
    } catch (e) {
      print('[NoteRepository] Error fetching notes: $e');
      return [];
    }
  }

  Future<List<NoteListItem>> getUserNotes(String userId) async {
    try {
      final response = await _dio.get(ApiEndpoints.notesByUser(userId));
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
    } catch (e) {
      print('[NoteRepository] Error fetching user notes: $e');
      return [];
    }
  }

  Future<bool> deleteNote(String noteId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.deleteNote(noteId));
      return response.statusCode == 200;
    } catch (e) {
      print('[NoteRepository] Error deleting note: $e');
      return false;
    }
  }

  Future<NoteListItem?> getNoteDetail(String noteId) async {
    try {
      final response = await _dio.get(ApiEndpoints.openNote(noteId));
      final data = response.data;

      if (data is Map<String, dynamic>) {
        if (data.containsKey('data') && data['data'] != null) {
          return NoteListItem.fromJson(data['data'] as Map<String, dynamic>);
        }
        return NoteListItem.fromJson(data);
      }
      return null;
    } catch (e) {
      print('[NoteRepository] Error fetching note detail: $e');
      return null;
    }
  }

  Future<List<CommentModel>> getComments(String noteId) async {
    try {
      final response = await _dio.get(ApiEndpoints.getComments(noteId));
      final data = response.data;
      List<dynamic> items;
      if (data is List) {
        items = data;
      } else if (data is Map && data['data'] != null) {
        items = data['data'] as List<dynamic>;
      } else {
        return [];
      }
      return items
          .whereType<Map<String, dynamic>>()
          .map((e) => CommentModel.fromJson(e))
          .toList();
    } catch (e) {
      print('[NoteRepository] Error fetching comments: $e');
      return [];
    }
  }

  Future<CommentModel?> addComment(String noteId, String content, {String? parentCommentId}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.addComment(noteId),
        data: {
          'content': content,
          if (parentCommentId != null) 'parentCommentId': parentCommentId,
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        return CommentModel.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('[NoteRepository] Error adding comment: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> toggleLike(String noteId) async {
    try {
      final response = await _dio.post(ApiEndpoints.likeNote(noteId));
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          return data['data'] as Map<String, dynamic>?;
        }
        return data as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> recordView(String noteId) async {
    try {
      await _dio.post(ApiEndpoints.viewNote(noteId));
    } catch (_) {}
  }

  Future<List<NoteListItem>> getLikedNotes() async {
    try {
      final response = await _dio.get(ApiEndpoints.likedNotes);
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
    } catch (e) {
      return [];
    }
  }
}
