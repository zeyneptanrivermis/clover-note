import '../../domain/entities/community_rule_entity.dart';

class CommunityRuleModel extends CommunityRuleEntity {
  const CommunityRuleModel({
    required super.id,
    required super.ruleName,
    required super.ruleDescription,
    required super.displayOrder,
  });

  factory CommunityRuleModel.fromJson(Map<String, dynamic> json) {
    return CommunityRuleModel(
      id: json['id']?.toString() ?? '',
      ruleName: json['ruleName']?.toString() ?? '',
      ruleDescription: json['ruleDescription']?.toString() ?? '',
      displayOrder: (json['displayOrder'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toRequestJson() => {
        'ruleName': ruleName,
        'ruleDescription': ruleDescription,
      };
}
