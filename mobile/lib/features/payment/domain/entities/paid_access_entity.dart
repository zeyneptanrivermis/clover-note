import 'package:mobile/core/enums/paid_access_status.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';

class PaidAccessEntity {
  final String id;
  final PaidResourceType resourceType;
  final String resourceId;
  final PaidAccessStatus status;
  final int? amountPaid;
  final String? currency;
  final DateTime grantedAt;
  final String? resourceTitle;

  const PaidAccessEntity({
    required this.id,
    required this.resourceType,
    required this.resourceId,
    required this.status,
    this.amountPaid,
    this.currency,
    required this.grantedAt,
    this.resourceTitle,
  });
}
