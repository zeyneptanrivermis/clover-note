import '../../domain/entities/checkout_session_entity.dart';

class CheckoutSessionModel extends CheckoutSessionEntity {
  const CheckoutSessionModel({
    required super.checkoutUrl,
    required super.sessionId,
  });

  factory CheckoutSessionModel.fromJson(Map<String, dynamic> json) {
    return CheckoutSessionModel(
      checkoutUrl: json['checkoutUrl'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
    );
  }

  CheckoutSessionEntity toEntity() => CheckoutSessionEntity(
        checkoutUrl: checkoutUrl,
        sessionId: sessionId,
      );
}
