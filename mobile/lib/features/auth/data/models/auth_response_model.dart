class AuthResponseModel {
  final String id;
  final String jwToken;
  final String email;
  final String userName;
  final String firstName;
  final String lastName;
  final List<String> roles;
  final bool isVerified;
  final String refreshToken;
  final String? avatarUrl;

  const AuthResponseModel({
    required this.id,
    required this.jwToken,
    required this.email,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.roles,
    required this.isVerified,
    required this.refreshToken,
    this.avatarUrl,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      id: json['id'] as String? ?? '',
      jwToken: json['jwToken'] as String? ?? json['JWToken'] as String? ?? '',
      email: json['email'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      roles: (json['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      isVerified: json['isVerified'] as bool? ?? false,
      refreshToken: json['refreshToken'] as String? ?? '',
      avatarUrl: (json['avatarUrl'] ?? json['imageUrl'] ?? json['profileImage'] ?? json['photoUrl'] ?? json['photo']) as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'jwToken': jwToken,
        'email': email,
        'userName': userName,
        'firstName': firstName,
        'lastName': lastName,
        'roles': roles,
        'isVerified': isVerified,
        'refreshToken': refreshToken,
        'avatarUrl': avatarUrl,
      };
}
