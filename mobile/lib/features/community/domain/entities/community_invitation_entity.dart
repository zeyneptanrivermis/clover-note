import 'package:equatable/equatable.dart';

class CommunityInvitationEntity extends Equatable {
  final String id;
  final String communityId;
  final String communityName;
  final String invitedUserId;
  final String invitedBy;
  final String invitedByName;
  final int invitedRole; // 1=Member, 2=Moderator, 3=Admin, 4=Owner
  final int status; // 1 = Pending, 2 = Accepted, 3 = Declined, 4 = Expired
  final DateTime expiresAt;
  final DateTime createdAt;

  const CommunityInvitationEntity({
    required this.id,
    required this.communityId,
    required this.communityName,
    required this.invitedUserId,
    required this.invitedBy,
    required this.invitedByName,
    this.invitedRole = 1,
    required this.status,
    required this.expiresAt,
    required this.createdAt,
  });

  String get roleName {
    switch (invitedRole) {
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

  String get statusName {
    switch (status) {
      case 1:
        return 'Beklemede';
      case 2:
        return 'Kabul Edildi';
      case 3:
        return 'Reddedildi';
      case 4:
        return 'Süresi Doldu';
      default:
        return 'Bilinmiyor';
    }
  }

  @override
  List<Object?> get props => [
        id,
        communityId,
        communityName,
        invitedUserId,
        invitedBy,
        invitedByName,
        invitedRole,
        status,
        expiresAt,
        createdAt,
      ];
}
