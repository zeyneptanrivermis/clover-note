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
    int parsedRole = 3; // Default to Viewer
    final roleVal = json['role'];
    if (roleVal is int) {
      // Backend enum: Member=1, Contributor=2, Admin=3, Owner=4
      // Flutter internal: 0=Owner, 1=Admin, 2=Editor, 3=Viewer
      switch (roleVal) {
        case 4:
          parsedRole = 0; // Owner
          break;
        case 3:
          parsedRole = 1; // Admin
          break;
        case 2:
          parsedRole = 2; // Editor/Contributor
          break;
        case 1:
          parsedRole = 3; // Member/Viewer
          break;
        default:
          parsedRole = 3;
      }
    } else if (roleVal is String) {
      switch (roleVal.toLowerCase()) {
        case 'owner':
          parsedRole = 0;
          break;
        case 'admin':
          parsedRole = 1;
          break;
        case 'contributor':
        case 'editor':
          parsedRole = 2;
          break;
        case 'viewer':
          parsedRole = 3;
          break;
        default:
          parsedRole = int.tryParse(roleVal) ?? 3;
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
