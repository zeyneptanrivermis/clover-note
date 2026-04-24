import 'package:equatable/equatable.dart';

class CommunityInvitationEntity extends Equatable {
  final String id;
  final String communityId;
  final String communityName;
  final String invitedUserId;
  final String invitedBy;
  final String invitedByName;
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
    required this.status,
    required this.expiresAt,
    required this.createdAt,
  });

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
        status,
        expiresAt,
        createdAt,
      ];
}
