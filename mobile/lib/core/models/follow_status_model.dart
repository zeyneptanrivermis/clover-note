import '../enums/follow_status.dart';
export '../enums/follow_status.dart';

class FollowStatusModel {
  final String userId;
  final bool isFollowing;
  final FollowStatus status;
  final int followerCount;
  final int followingCount;

  FollowStatusModel({
    required this.userId,
    required this.isFollowing,
    required this.status,
    required this.followerCount,
    required this.followingCount,
  });

  factory FollowStatusModel.fromJson(Map<String, dynamic> json) {
    // Handle both PascalCase (backend) and camelCase (dart convention)
    return FollowStatusModel(
      userId: (json['userId'] ?? json['UserId'])?.toString() ?? '',
      isFollowing: json['isFollowing'] ?? json['IsFollowing'] ?? false,
      status: _mapToStatus(json['status'] ?? json['Status']),
      followerCount: json['followerCount'] ?? json['FollowerCount'] ?? 0,
      followingCount: json['followingCount'] ?? json['FollowingCount'] ?? 0,
    );
  }

  static FollowStatus _mapToStatus(dynamic value) {
    if (value is int) {
      switch (value) {
        case 1: return FollowStatus.pending;
        case 2: return FollowStatus.following;
        case 0:
        default: return FollowStatus.none;
      }
    }
    if (value is String) {
      switch (value.toLowerCase()) {
        case 'pending': return FollowStatus.pending;
        case 'following': return FollowStatus.following;
        case 'none':
        default: return FollowStatus.none;
      }
    }
    return FollowStatus.none;
  }
}
