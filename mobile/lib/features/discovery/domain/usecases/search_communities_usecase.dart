import 'package:dartz/dartz.dart';
import 'package:mobile/core/error/failures.dart';
import 'package:mobile/core/usecases/usecase.dart';
import 'package:mobile/features/community/data/models/community_model.dart';
import '../entities/search_result_entity.dart';
import '../repositories/i_search_repository.dart';

class SearchCommunitiesUseCase implements UseCase<List<CommunityModel>, SearchQueryParams> {
  final ISearchRepository repository;
  SearchCommunitiesUseCase(this.repository);

  @override
  Future<Either<Failure, List<CommunityModel>>> call(SearchQueryParams params) =>
      repository.searchCommunities(params);
}
