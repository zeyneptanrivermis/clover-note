import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../models/create_note_request.dart';
import '../entities/note_entity.dart';
import '../models/update_note_request.dart';

abstract class INoteRepository {
  Future<Either<Failure, String?>> createNote(CreateNoteRequest request);
  Future<Either<Failure, List<NoteEntity>>> getNotes({String? repositoryId});
  Future<Either<Failure, List<NoteEntity>>> getCommunityNotes(String communityId);
  Future<Either<Failure, NoteEntity>> getNoteById(String id);
  Future<Either<Failure, bool>> updateNote(String id, UpdateNoteRequest request);
  Future<Either<Failure, bool>> shareNote(String id, List<String> userIds);
}








