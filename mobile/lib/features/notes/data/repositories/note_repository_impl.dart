import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/models/create_note_request.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/models/update_note_request.dart';
import '../../domain/repositories/note_repository.dart';
import '../datasources/note_remote_data_source.dart';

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
}








