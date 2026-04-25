import '../../domain/entities/member_entity.dart';

class MemberModel extends MemberEntity {
  const MemberModel({
    required super.userId,
    required super.userName,
    super.fullName,
    super.avatarUrl,
    required super.role,
    required super.joinedAt,
  });

  factory MemberModel.fromJson(Map<String, dynamic> json) {
    // Backend enum: Member=1, Contributor=2, Admin=3, Owner=4
    final roleVal = json['role'];
    int parsedRole = 1; // Default to Member

    if (roleVal is int) {
      parsedRole = roleVal; // Direkt backend enum değerini al
    } else if (roleVal is String) {
      switch (roleVal.toLowerCase()) {
        case 'owner':
          parsedRole = 4;
          break;
        case 'admin':
          parsedRole = 3;
          break;
        case 'contributor':
          parsedRole = 2;
          break;
        case 'member':
          parsedRole = 1;
          break;
        default:
          parsedRole = int.tryParse(roleVal) ?? 1;
      }
    }

    return MemberModel(
      userId: json['userId']?.toString() ?? json['id']?.toString() ?? '',
      userName: json['userName']?.toString() ?? json['username']?.toString() ?? '',
      fullName: json['fullName']?.toString(),
      avatarUrl: json['avatarUrl']?.toString(),
      role: parsedRole,
      joinedAt: json['joinedAt'] != null
          ? DateTime.tryParse(json['joinedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  MemberEntity toEntity() => MemberEntity(
        userId: userId,
        userName: userName,
        fullName: fullName,
        avatarUrl: avatarUrl,
        role: role,
        joinedAt: joinedAt,
      );
}
