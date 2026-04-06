enum FollowStatus {
  none(0),
  pending(1),
  following(2);

  final int value;
  const FollowStatus(this.value);

  factory FollowStatus.fromInt(int value) {
    return FollowStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => FollowStatus.none,
    );
  }
}
