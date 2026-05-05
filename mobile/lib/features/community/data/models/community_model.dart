import '../../domain/entities/community_entity.dart';

class CommunityModel extends CommunityEntity {
  const CommunityModel({
    required super.id,
    required super.name,
    required super.description,
    super.avatarUrl,
    super.bannerUrl,
    super.storyUrl,
    required super.categoryId,
    required super.category,
    required super.memberCount,
    required super.visibility,
    required super.ownerId,
    required super.ownerName,
    required super.isJoined,
    super.userRole,
    super.createdAt,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json) {
    DateTime? createdAt;
    final rawDate = json['createdAt'] as String?;
    if (rawDate != null) {
      createdAt = DateTime.tryParse(rawDate);
    }
    return CommunityModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      bannerUrl: json['bannerUrl'] as String?,
      storyUrl: json['storyUrl'] as String?,
      categoryId: json['categoryId'] as int? ?? 0,
      category: json['category'] as String? ?? '',
      memberCount: json['memberCount'] as int? ?? 0,
      visibility: _parseVisibility(json['visibility']),
      ownerId: json['ownerId'] as String? ?? '',
      ownerName: json['ownerName'] as String? ?? '',
      isJoined: json['isJoined'] as bool? ?? false,
      userRole: json['userRole'] as int?,
      createdAt: createdAt,
    );
  }

  static String _parseVisibility(dynamic value) {
    if (value is int) {
      switch (value) {
        case 1: return 'Public';
        case 2: return 'Private';
        case 3: return 'Shared';
        default: return 'Public';
      }
    }
    return value?.toString() ?? 'Public';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'avatarUrl': avatarUrl,
        'bannerUrl': bannerUrl,
        'storyUrl': storyUrl,
        'categoryId': categoryId,
        'category': category,
        'memberCount': memberCount,
        'visibility': visibility,
        'ownerId': ownerId,
        'ownerName': ownerName,
        'isJoined': isJoined,
        'userRole': userRole,
        'createdAt': createdAt?.toIso8601String(),
      };
}
