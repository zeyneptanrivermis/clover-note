class MemberEntity {
  final String userId;
  final String userName;
  final String? fullName;
  final String? avatarUrl;
  final int role; // 1 = Member, 2 = Contributor, 3 = Admin, 4 = Owner
  final DateTime joinedAt;

  const MemberEntity({
    required this.userId,
    required this.userName,
    this.fullName,
    this.avatarUrl,
    required this.role,
    required this.joinedAt,
  });

  String get roleName {
    switch (role) {
      case 1:
        return 'Üye';
      case 2:
        return 'Katkıcı';
      case 3:
        return 'Admin';
      case 4:
        return 'Sahip';
      default:
        return 'Üye';
    }
  }

  bool get isOwner => role == 4;
}
