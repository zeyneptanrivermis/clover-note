import 'package:mobile/core/enums/paid_resource_type.dart';

class PricingEntity {
  final String id;
  final PaidResourceType resourceType;
  final String resourceId;
  final String stripePriceId;
  final String stripeProductId;
  final int unitAmount;
  final String currency;
  final bool isActive;

  const PricingEntity({
    required this.id,
    required this.resourceType,
    required this.resourceId,
    required this.stripePriceId,
    required this.stripeProductId,
    required this.unitAmount,
    required this.currency,
    required this.isActive,
  });

  String get formattedPrice =>
      '${(unitAmount / 100).toStringAsFixed(2)} ${currency.toUpperCase()}';
}
