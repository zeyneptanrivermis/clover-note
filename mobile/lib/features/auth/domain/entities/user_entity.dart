class UserEntity {
  final String id;
  final String appUserId; // Domain Users tablosundaki ID — creatorId ile karşılaştırmak için
  final String email;
  final String userName;
  final String firstName;
  final String lastName;
  final List<String> roles;
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.appUserId,
    required this.email,
    required this.userName,
    required this.firstName,
    required this.lastName,
    required this.roles,
    this.avatarUrl,
  });
}








