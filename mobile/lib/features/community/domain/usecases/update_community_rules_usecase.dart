import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_community_repository.dart';

class UpdateCommunityRuleRequest {
  final String ruleName;
  final String ruleDescription;
  const UpdateCommunityRuleRequest({required this.ruleName, required this.ruleDescription});
}

class UpdateCommunityRulesParams {
  final String communityId;
  final List<UpdateCommunityRuleRequest> rules;
  const UpdateCommunityRulesParams({required this.communityId, required this.rules});
}

class UpdateCommunityRulesUseCase {
  final ICommunityRepository _repository;
  UpdateCommunityRulesUseCase(this._repository);

  Future<Either<Failure, bool>> call(UpdateCommunityRulesParams params) {
    return _repository.updateCommunityRules(
      communityId: params.communityId,
      rules: params.rules.map((r) => {'ruleName': r.ruleName, 'ruleDescription': r.ruleDescription}).toList(),
    );
  }
}
