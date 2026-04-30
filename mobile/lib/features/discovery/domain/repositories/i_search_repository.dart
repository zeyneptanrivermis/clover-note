import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/features/community/data/models/community_model.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';
import '../entities/search_result_entity.dart';

abstract class ISearchRepository {
  Future<Either<Failure, GlobalSearchResultEntity>> globalSearch(String query);
  Future<Either<Failure, List<NoteListItem>>> searchNotes(SearchQueryParams params);
  Future<Either<Failure, List<CommunityModel>>> searchCommunities(SearchQueryParams params);
}
