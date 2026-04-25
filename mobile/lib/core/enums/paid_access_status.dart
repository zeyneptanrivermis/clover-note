enum PaidAccessStatus {
  purchased(0),
  granted(1),
  refunded(2);

  final int value;
  const PaidAccessStatus(this.value);

  static PaidAccessStatus fromInt(int value) {
    return PaidAccessStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaidAccessStatus.purchased,
    );
  }

  String toDisplayString() {
    switch (this) {
      case PaidAccessStatus.purchased:
        return 'Satın Alındı';
      case PaidAccessStatus.granted:
        return 'Ücretsiz Verildi';
      case PaidAccessStatus.refunded:
        return 'İade Edildi';
    }
  }
}
