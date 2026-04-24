enum PaidResourceType {
  note(0),
  repository(1);

  final int value;
  const PaidResourceType(this.value);

  static PaidResourceType fromInt(int value) {
    return PaidResourceType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => PaidResourceType.note,
    );
  }

  String toDisplayString() {
    switch (this) {
      case PaidResourceType.note:
        return 'Not';
      case PaidResourceType.repository:
        return 'Depo';
    }
  }
}
