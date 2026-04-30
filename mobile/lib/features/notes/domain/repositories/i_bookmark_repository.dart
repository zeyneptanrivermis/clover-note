import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../notes/data/models/note_list_item.dart';

abstract class IBookmarkRepository {
  Future<Either<Failure, bool>> bookmarkNote(String noteId);
  Future<Either<Failure, bool>> removeBookmark(String noteId);
  Future<Either<Failure, bool>> isBookmarked(String noteId);
  Future<Either<Failure, List<NoteListItem>>> getMyBookmarks();
  Future<Either<Failure, int>> getBookmarkCount(String noteId);
}
