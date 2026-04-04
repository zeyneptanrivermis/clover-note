import 'dart:convert';

enum FollowStatus {
  none(0),
  pending(1),
  following(2);

  final int value;
  const FollowStatus(this.value);

  factory FollowStatus.fromInt(int value) {
    return FollowStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => FollowStatus.none,
    );
  }
}

class UserSearchResult {
  final String id;
  final String fullName;
  final String userName;
  final String? avatarUrl;
  final FollowStatus followStatus;

  UserSearchResult({
    required this.id,
    required this.fullName,
    required this.userName,
    this.avatarUrl,
    required this.followStatus,
  });

  factory UserSearchResult.fromJson(Map<String, dynamic> json) {
    return UserSearchResult(
      id: json['id'],
      fullName: json['fullName'],
      userName: json['userName'],
      avatarUrl: json['avatarUrl'],
      followStatus: FollowStatus.fromInt(json['followStatus']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'userName': userName,
      'avatarUrl': avatarUrl,
      'followStatus': followStatus.value,
    };
  }
}








