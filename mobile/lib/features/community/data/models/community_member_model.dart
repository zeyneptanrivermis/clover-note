import '../../domain/entities/community_member_entity.dart';

class CommunityMemberModel extends CommunityMemberEntity {
  const CommunityMemberModel({
    required super.userId,
    required super.userName,
    super.fullName,
    super.avatarUrl,
    required super.role,
    required super.joinedAt,
    super.isBanned = false,
    super.banReason,
  });

  factory CommunityMemberModel.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>?;
    
    return CommunityMemberModel(
      userId: json['userId'] as String? ?? userJson?['id'] as String? ?? '',
      userName: userJson?['userName'] as String? ?? json['userName'] as String? ?? '',
      fullName: userJson?['fullName'] as String? ?? json['fullName'] as String?,
      avatarUrl: userJson?['avatarUrl'] as String? ?? json['avatarUrl'] as String?,
      role: json['role'] as int? ?? 1,
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'] as String)
          : DateTime.now(),
      isBanned: json['isBanned'] as bool? ?? false,
      banReason: json['banReason'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'userName': userName,
        'fullName': fullName,
        'avatarUrl': avatarUrl,
        'role': role,
        'joinedAt': joinedAt.toIso8601String(),
        'isBanned': isBanned,
        'banReason': banReason,
      };
}
