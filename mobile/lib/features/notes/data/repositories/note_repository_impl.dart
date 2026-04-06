<<<<<<< Updated upstream
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
=======
import 'package:dio/dio.dart';
import 'package:mobile/core/network/network.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
>>>>>>> Stashed changes
import '../../domain/models/create_note_request.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/models/update_note_request.dart';
import '../../domain/repositories/note_repository.dart';
<<<<<<< Updated upstream
import '../datasources/note_remote_data_source.dart';
=======
import '../models/note_list_item.dart';
>>>>>>> Stashed changes

class NoteRepositoryImpl implements INoteRepository {
  final NoteRemoteDataSource _remoteDataSource;

  NoteRepositoryImpl({required NoteRemoteDataSource remoteDataSource}) 
      : _remoteDataSource = remoteDataSource;

  @override
  Future<Either<Failure, bool>> createNote(CreateNoteRequest request) async {
    try {
      final result = await _remoteDataSource.createNote(request);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteEntity>>> getNotes({String? repositoryId}) async {
    try {
      final models = await _remoteDataSource.getNotes(repositoryId: repositoryId);
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, NoteEntity>> getNoteById(String id) async {
    try {
      final model = await _remoteDataSource.getNoteById(id);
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
      final result = await _remoteDataSource.updateNote(id, request);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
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

  Future<bool> deleteNote(String noteId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.deleteNote(noteId));
      return response.statusCode == 200;
    } catch (e) {
      print('[NoteRepository] Error deleting note: $e');
      return false;
    }
  }

  @override
  Future<NoteListItem?> getNoteById(String noteId) async {
    try {
      final response = await _dio.get(ApiEndpoints.openNote(noteId));
      final data = response.data;

      if (data is Map<String, dynamic> && data['data'] != null) {
        return NoteListItem.fromJson(data['data'] as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('[NoteRepository] Error fetching note detail: $e');
      return null;
    }
  }
}
