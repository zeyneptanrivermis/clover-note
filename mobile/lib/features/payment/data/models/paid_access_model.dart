import 'package:mobile/core/enums/paid_access_status.dart';
import 'package:mobile/core/enums/paid_resource_type.dart';
import '../../domain/entities/paid_access_entity.dart';

class PaidAccessModel extends PaidAccessEntity {
  const PaidAccessModel({
    required super.id,
    required super.resourceType,
    required super.resourceId,
    required super.status,
    super.amountPaid,
    super.currency,
    required super.grantedAt,
    super.resourceTitle,
  });

  factory PaidAccessModel.fromJson(Map<String, dynamic> json) {
    return PaidAccessModel(
      id: json['id'] as String,
      resourceType: PaidResourceType.fromInt(json['resourceType'] as int? ?? 0),
      resourceId: json['resourceId'] as String,
      status: PaidAccessStatus.fromInt(json['status'] as int? ?? 0),
      amountPaid: (json['amountPaid'] as num?)?.toInt(),
      currency: json['currency'] as String?,
      grantedAt: json['grantedAt'] != null
          ? DateTime.parse(json['grantedAt'] as String)
          : DateTime.now(),
      resourceTitle: json['resourceTitle'] as String?,
    );
  }

  PaidAccessEntity toEntity() => PaidAccessEntity(
        id: id,
        resourceType: resourceType,
        resourceId: resourceId,
        status: status,
        amountPaid: amountPaid,
        currency: currency,
        grantedAt: grantedAt,
        resourceTitle: resourceTitle,
      );
}
