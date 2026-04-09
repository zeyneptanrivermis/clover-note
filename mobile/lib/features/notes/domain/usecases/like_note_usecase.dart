import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../data/datasources/note_remote_data_source.dart';
import '../repositories/note_repository.dart';

class LikeNoteUseCase implements UseCase<LikeResult, String> {
  final INoteRepository repository;

  LikeNoteUseCase(this.repository);

  @override
  Future<Either<Failure, LikeResult>> call(String id) async {
    return await repository.likeNote(id);
  }
}
