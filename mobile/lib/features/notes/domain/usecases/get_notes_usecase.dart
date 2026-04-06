import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class GetNotesUseCase implements UseCase<List<NoteEntity>, String?> {
  final INoteRepository repository;

  GetNotesUseCase(this.repository);

  @override
  Future<Either<Failure, List<NoteEntity>>> call(String? repositoryId) async {
    return await repository.getNotes(repositoryId: repositoryId);
  }
}
