import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/note_repository.dart';

class ViewNoteUseCase implements UseCase<bool, String> {
  final INoteRepository repository;

  ViewNoteUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String id) async {
    return await repository.viewNote(id);
  }
}
