import 'package:mobile/core/enums/paid_resource_type.dart';
import '../../domain/entities/pricing_entity.dart';

class PricingModel extends PricingEntity {
  const PricingModel({
    required super.id,
    required super.resourceType,
    required super.resourceId,
    required super.stripePriceId,
    required super.stripeProductId,
    required super.unitAmount,
    required super.currency,
    required super.isActive,
  });

  factory PricingModel.fromJson(Map<String, dynamic> json) {
    return PricingModel(
      id: (json['id'] ?? json['Id'])?.toString() ?? '',
      resourceType: PaidResourceType.fromInt((json['resourceType'] ?? json['ResourceType']) as int? ?? 0),
      resourceId: (json['resourceId'] ?? json['ResourceId'])?.toString() ?? '',
      stripePriceId: (json['stripePriceId'] ?? json['StripePriceId']) as String? ?? '',
      stripeProductId: (json['stripeProductId'] ?? json['StripeProductId']) as String? ?? '',
      unitAmount: (json['unitAmount'] ?? json['UnitAmount'] as num?)?.toInt() ?? 0,
      currency: (json['currency'] ?? json['Currency']) as String? ?? 'try',
      isActive: (json['isActive'] ?? json['IsActive']) as bool? ?? false,
    );
  }

  PricingEntity toEntity() => PricingEntity(
        id: id,
        resourceType: resourceType,
        resourceId: resourceId,
        stripePriceId: stripePriceId,
        stripeProductId: stripeProductId,
        unitAmount: unitAmount,
        currency: currency,
        isActive: isActive,
      );
}
