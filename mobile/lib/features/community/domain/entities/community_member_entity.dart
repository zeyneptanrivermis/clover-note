import 'package:equatable/equatable.dart';

class CommunityMemberEntity extends Equatable {
  final String userId;
  final String userName;
  final String? fullName;
  final String? avatarUrl;
  final int role; // 1 = Member, 2 = Moderator, 3 = Admin, 4 = Owner
  final DateTime joinedAt;
  final bool isBanned;
  final String? banReason;

  const CommunityMemberEntity({
    required this.userId,
    required this.userName,
    this.fullName,
    this.avatarUrl,
    required this.role,
    required this.joinedAt,
    this.isBanned = false,
    this.banReason,
  });

  String get roleName {
    switch (role) {
      case 1:
        return 'Üye';
      case 2:
        return 'Moderatör';
      case 3:
        return 'Admin';
      case 4:
        return 'Sahip';
      default:
        return 'Üye';
    }
  }

  bool get isOwner => role == 4;
  bool get isAdminOrOwner => role >= 3;

  @override
  List<Object?> get props => [
        userId,
        userName,
        fullName,
        avatarUrl,
        role,
        joinedAt,
        isBanned,
        banReason,
      ];
}
