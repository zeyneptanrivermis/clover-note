import 'package:mobile/core/enums/paid_resource_type.dart';

class GrantAccessRequest {
  final PaidResourceType resourceType;
  final String resourceId;
  final String targetUserId;

  const GrantAccessRequest({
    required this.resourceType,
    required this.resourceId,
    required this.targetUserId,
  });

  Map<String, dynamic> toJson() => {
        'resourceType': resourceType.value,
        'resourceId': resourceId,
        'targetUserId': targetUserId,
      };
}
