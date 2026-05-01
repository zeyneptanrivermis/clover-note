import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/network/api/api_endpoints.dart';
import 'package:mobile/core/network/api/dio_client.dart';
import '../../domain/repositories/i_collection_repository.dart';
import '../models/collection_model.dart';
import '../models/note_list_item.dart';

class CollectionRepositoryImpl implements ICollectionRepository {
  final _dio = DioClient.instance.dio;

  @override
  Future<Either<Failure, List<CollectionModel>>> getMyCollections() async {
    try {
      final response = await _dio.get(ApiEndpoints.collections);
      final data = response.data as List;
      return Right(data.map((e) => CollectionModel.fromJson(e as Map<String, dynamic>)).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> createCollection(String name, {bool isPublic = false}) async {
    try {
      final response = await _dio.post(ApiEndpoints.collections, data: {
        'name': name,
        'isPublic': isPublic,
      });
      return Right(response.data['id'] as String);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteCollection(String id) async {
    try {
      final response = await _dio.delete(ApiEndpoints.collectionById(id));
      return Right(response.statusCode == 200);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<NoteListItem>>> getCollectionNotes(String id) async {
    try {
      final response = await _dio.get(ApiEndpoints.collectionNotes(id));
      final data = response.data as List;
      return Right(data.map((e) => NoteListItem.fromJson(e as Map<String, dynamic>)).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> addNoteToCollection(String collectionId, String noteId) async {
    try {
      final response = await _dio.post(ApiEndpoints.collectionNote(collectionId, noteId));
      return Right(response.statusCode == 200);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> removeNoteFromCollection(String collectionId, String noteId) async {
    try {
      final response = await _dio.delete(ApiEndpoints.collectionNote(collectionId, noteId));
      return Right(response.statusCode == 200);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
