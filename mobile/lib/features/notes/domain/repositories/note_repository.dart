import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../models/create_note_request.dart';
<<<<<<< Updated upstream
import '../entities/note_entity.dart';
import '../models/update_note_request.dart';

abstract class INoteRepository {
  Future<Either<Failure, bool>> createNote(CreateNoteRequest request);
  Future<Either<Failure, List<NoteEntity>>> getNotes({String? repositoryId});
  Future<Either<Failure, NoteEntity>> getNoteById(String id);
  Future<Either<Failure, bool>> updateNote(String id, UpdateNoteRequest request);
=======
import '../../data/models/note_list_item.dart';

abstract class INoteRepository {
  Future<bool> createNote(CreateNoteRequest request);
  Future<NoteListItem?> getNoteById(String id);
>>>>>>> Stashed changes
}








