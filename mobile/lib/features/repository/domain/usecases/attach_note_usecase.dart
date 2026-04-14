import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_repository_repository.dart';

class AttachNoteParams {
  final String repositoryId;
  final String noteId;

  AttachNoteParams({required this.repositoryId, required this.noteId});
}

class AttachNoteUseCase implements UseCase<bool, AttachNoteParams> {
  final IRepositoryRepository _repository;

  AttachNoteUseCase(this._repository);

  @override
  Future<Either<Failure, bool>> call(AttachNoteParams params) {
    return _repository.attachNote(params.repositoryId, params.noteId);
  }
}
