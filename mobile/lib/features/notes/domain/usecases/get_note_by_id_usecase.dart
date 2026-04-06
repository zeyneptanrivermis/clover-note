import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class GetNoteByIdUseCase implements UseCase<NoteEntity, String> {
  final INoteRepository repository;

  GetNoteByIdUseCase(this.repository);

  @override
  Future<Either<Failure, NoteEntity>> call(String id) async {
    return await repository.getNoteById(id);
  }
}
