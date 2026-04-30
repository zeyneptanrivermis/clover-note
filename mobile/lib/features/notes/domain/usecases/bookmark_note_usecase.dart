import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/i_bookmark_repository.dart';

class BookmarkNoteUseCase implements UseCase<bool, String> {
  final IBookmarkRepository repository;
  BookmarkNoteUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.bookmarkNote(params);
}

class RemoveBookmarkUseCase implements UseCase<bool, String> {
  final IBookmarkRepository repository;
  RemoveBookmarkUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.removeBookmark(params);
}
