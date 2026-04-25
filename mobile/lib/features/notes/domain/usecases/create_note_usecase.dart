import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../models/create_note_request.dart';
import '../repositories/note_repository.dart';

class CreateNoteUseCase implements UseCase<String?, CreateNoteRequest> {
  final INoteRepository repository;

  CreateNoteUseCase(this.repository);

  @override
  Future<Either<Failure, String?>> call(CreateNoteRequest params) async {
    return await repository.createNote(params);
  }
}
