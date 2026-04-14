class MemberEntity {
  final String userId;
  final String userName;
  final String? fullName;
  final String? avatarUrl;
  final int role; // 1 = Owner, 2 = Editor, 3 = Viewer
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
      case 0:
        return 'Sahip';
      case 1:
        return 'Admin';
      case 2:
        return 'Editör';
      case 3:
        return 'Görüntüleyici';
      default:
        return 'Üye';
    }
  }

  bool get isOwner => role == 0;
}
