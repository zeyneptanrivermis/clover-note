import '../../domain/entities/community_invitation_entity.dart';

class CommunityInvitationModel extends CommunityInvitationEntity {
  const CommunityInvitationModel({
    required super.id,
    required super.communityId,
    required super.communityName,
    required super.invitedUserId,
    required super.invitedBy,
    required super.invitedByName,
    super.invitedRole = 1,
    required super.status,
    required super.expiresAt,
    required super.createdAt,
  });

  factory CommunityInvitationModel.fromJson(Map<String, dynamic> json) {
    return CommunityInvitationModel(
      id: json['id'] as String,
      communityId: json['communityId'] as String,
      communityName: json['communityName'] as String? ?? '',
      invitedUserId: json['invitedUserId'] as String,
      invitedBy: json['invitedBy'] as String,
      invitedByName: json['invitedByName'] as String? ?? '',
      invitedRole: json['invitedRole'] as int? ?? 1,
      status: json['status'] as int? ?? 1,
      expiresAt: json['expiresAt'] != null
          ? DateTime.parse(json['expiresAt'] as String)
          : DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'communityId': communityId,
        'communityName': communityName,
        'invitedUserId': invitedUserId,
        'invitedBy': invitedBy,
        'invitedByName': invitedByName,
        'invitedRole': invitedRole,
        'status': status,
        'expiresAt': expiresAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };
}
