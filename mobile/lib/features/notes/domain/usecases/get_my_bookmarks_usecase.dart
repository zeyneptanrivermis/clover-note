import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../notes/data/models/note_list_item.dart';
import '../repositories/i_bookmark_repository.dart';

class GetMyBookmarksUseCase implements UseCase<List<NoteListItem>, NoParams> {
  final IBookmarkRepository repository;
  GetMyBookmarksUseCase(this.repository);

  @override
  Future<Either<Failure, List<NoteListItem>>> call(NoParams params) =>
      repository.getMyBookmarks();
}

class GetBookmarkStatusUseCase implements UseCase<bool, String> {
  final IBookmarkRepository repository;
  GetBookmarkStatusUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(String params) =>
      repository.isBookmarked(params);
}
