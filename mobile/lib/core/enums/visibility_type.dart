enum VisibilityType {
  followersOnly(0),
  public(1),
  private(2),
  shared(3);

  final int value;
  const VisibilityType(this.value);

  static VisibilityType fromInt(int value) {
    return VisibilityType.values.firstWhere(
      (e) => e.value == value,
      orElse: () => VisibilityType.private,
    );
  }

  String toDisplayString() {
    switch (this) {
      case VisibilityType.public:
        return 'Açık';
      case VisibilityType.private:
        return 'Gizli';
      case VisibilityType.followersOnly:
        return 'Takipçilere Özel';
      case VisibilityType.shared:
        return 'Paylaşımlı';
    }
  }
}
