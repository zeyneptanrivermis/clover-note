import '../../domain/entities/user_entity.dart';

class AuthModel extends UserEntity {
  final String jwToken;
  final String refreshToken;

  const AuthModel({
    required super.id,
    required super.appUserId,
    required super.email,
    required super.userName,
    required super.firstName,
    required super.lastName,
    required super.roles,
    required this.jwToken,
    required this.refreshToken,
    super.avatarUrl,
  });

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      id: json['id']?.toString() ?? '',
      appUserId: json['appUserId']?.toString() ?? json['AppUserId']?.toString() ?? '',
      jwToken: json['jwToken'] as String? ?? json['JWToken'] as String? ?? '',
      email: json['email'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      firstName: json['firstName'] as String? ?? json['FirstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? json['LastName'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      refreshToken: json['refreshToken'] as String? ?? '',
      avatarUrl: (json['avatarUrl'] ?? json['imageUrl'] ?? json['photoUrl']) as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'appUserId': appUserId,
        'jwToken': jwToken,
        'email': email,
        'userName': userName,
        'firstName': firstName,
        'lastName': lastName,
        'roles': roles,
        'refreshToken': refreshToken,
        'avatarUrl': avatarUrl,
      };

  UserEntity toEntity() => UserEntity(
        id: id,
        appUserId: appUserId,
        email: email,
        userName: userName,
        firstName: firstName,
        lastName: lastName,
        roles: roles,
        avatarUrl: avatarUrl,
      );
}








