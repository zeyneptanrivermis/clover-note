import 'package:equatable/equatable.dart';

class CommunityRuleEntity extends Equatable {
  final String id;
  final String ruleName;
  final String ruleDescription;
  final int displayOrder;

  const CommunityRuleEntity({
    required this.id,
    required this.ruleName,
    required this.ruleDescription,
    required this.displayOrder,
  });

  @override
  List<Object?> get props => [id, ruleName, ruleDescription, displayOrder];
}
