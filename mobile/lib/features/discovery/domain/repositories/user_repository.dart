import 'package:mobile/core/models/user_search_result.dart';

abstract class UserRepository {
  Future<List<UserSearchResult>> searchUsers(String query, {int pageNumber = 1, int pageSize = 10});
}
