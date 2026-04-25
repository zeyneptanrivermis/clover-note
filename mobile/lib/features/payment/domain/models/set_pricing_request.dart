import 'package:mobile/core/enums/paid_resource_type.dart';

class SetPricingRequest {
  final PaidResourceType resourceType;
  final String resourceId;
  final String? stripePriceId;
  final String? stripeProductId;
  final int unitAmount;
  final String currency;

  const SetPricingRequest({
    required this.resourceType,
    required this.resourceId,
    this.stripePriceId,
    this.stripeProductId,
    required this.unitAmount,
    this.currency = 'try',
  });

  Map<String, dynamic> toJson() => {
        'resourceType': resourceType.value,
        'resourceId': resourceId,
        if (stripePriceId != null) 'stripePriceId': stripePriceId,
        if (stripeProductId != null) 'stripeProductId': stripeProductId,
        'unitAmount': unitAmount,
        'currency': currency,
      };
}
