import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/note_entity.dart';
import '../repositories/note_repository.dart';

class GetCommunityNotesUseCase implements UseCase<List<NoteEntity>, String> {
  final INoteRepository repository;

  GetCommunityNotesUseCase(this.repository);

  @override
  Future<Either<Failure, List<NoteEntity>>> call(String communityId) async {
    return await repository.getCommunityNotes(communityId);
  }
}
