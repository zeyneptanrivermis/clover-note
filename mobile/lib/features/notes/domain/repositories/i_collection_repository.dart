import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../data/models/collection_model.dart';
import '../../data/models/note_list_item.dart';

abstract class ICollectionRepository {
  Future<Either<Failure, List<CollectionModel>>> getMyCollections();
  Future<Either<Failure, String>> createCollection(String name, {bool isPublic = false});
  Future<Either<Failure, bool>> deleteCollection(String id);
  Future<Either<Failure, List<NoteListItem>>> getCollectionNotes(String id);
  Future<Either<Failure, bool>> addNoteToCollection(String collectionId, String noteId);
  Future<Either<Failure, bool>> removeNoteFromCollection(String collectionId, String noteId);
}
