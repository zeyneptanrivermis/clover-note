import 'package:mobile/core/models/user_search_result.dart';
import 'package:mobile/features/community/data/models/community_model.dart';
import 'package:mobile/features/notes/data/models/note_list_item.dart';

class GlobalSearchResultEntity {
  final List<UserSearchResult> users;
  final List<CommunityModel> communities;
  final List<NoteListItem> notes;

  const GlobalSearchResultEntity({
    required this.users,
    required this.communities,
    required this.notes,
  });

  static GlobalSearchResultEntity empty() => const GlobalSearchResultEntity(
        users: [],
        communities: [],
        notes: [],
      );
}

class SearchQueryParams {
  final String query;
  final int pageNumber;
  final int pageSize;

  SearchQueryParams({required this.query, this.pageNumber = 1, this.pageSize = 20});
}
