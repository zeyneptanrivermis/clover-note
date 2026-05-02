import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/community_rule_entity.dart';
import '../repositories/i_community_repository.dart';

class GetCommunityRulesUseCase {
  final ICommunityRepository _repository;
  GetCommunityRulesUseCase(this._repository);

  Future<Either<Failure, List<CommunityRuleEntity>>> call(String communityId) {
    return _repository.getCommunityRules(communityId);
  }
}
