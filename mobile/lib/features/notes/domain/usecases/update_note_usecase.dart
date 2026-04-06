import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/update_note_request.dart';
import '../repositories/note_repository.dart';

class UpdateNoteUseCase implements UseCase<bool, UpdateNoteParams> {
  final INoteRepository repository;

  UpdateNoteUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(UpdateNoteParams params) async {
    return await repository.updateNote(params.id, params.request);
  }
}

class UpdateNoteParams {
  final String id;
  final UpdateNoteRequest request;

  UpdateNoteParams({required this.id, required this.request});
}
