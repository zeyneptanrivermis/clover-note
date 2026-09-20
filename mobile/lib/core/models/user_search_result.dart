import 'dart:convert';
import '../enums/follow_status.dart';
export '../enums/follow_status.dart';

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
    // Handle follow status from either bool (IsFollowing), isPending, or int (followStatus)
    dynamic rawFollowStatus = json['followStatus'] ?? json['FollowStatus'] ?? json['isFollowing'] ?? json['IsFollowing'];
    bool isPending = (json['isPending'] ?? json['IsPending']) == true;
    FollowStatus status = FollowStatus.none;
    
    if (isPending) {
      status = FollowStatus.pending;
    } else if (rawFollowStatus is bool) {
      status = rawFollowStatus ? FollowStatus.following : FollowStatus.none;
    } else if (rawFollowStatus is int) {
      status = FollowStatus.fromInt(rawFollowStatus);
    }

    return UserSearchResult(
      id: (json['id'] ?? json['Id'] ?? json['userId'] ?? json['UserId'])?.toString() ?? '',
      fullName: (json['fullName'] ?? json['FullName'] ?? json['name'] ?? json['Name'])?.toString() ?? '',
      userName: (json['userName'] ?? json['UserName'] ?? json['username'] ?? json['Username'])?.toString() ?? '',
      avatarUrl: (json['avatarUrl'] ?? json['AvatarUrl'] ?? json['imageUrl'] ?? json['ImageUrl'])?.toString(),
      followStatus: status,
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








