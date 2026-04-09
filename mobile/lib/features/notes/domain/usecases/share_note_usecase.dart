import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/note_repository.dart';

class ShareNoteParams {
  final String id;
  final List<String> userIds;

  ShareNoteParams({required this.id, required this.userIds});
}

class ShareNoteUseCase {
  final INoteRepository repository;

  ShareNoteUseCase(this.repository);

  Future<Either<Failure, bool>> call(ShareNoteParams params) async {
    return await repository.shareNote(params.id, params.userIds);
  }
}
