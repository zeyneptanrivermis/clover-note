import 'package:equatable/equatable.dart';

class CommunityEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? storyUrl;
  final int categoryId;
  final String category;
  final int memberCount;
  final String visibility;
  final String ownerId;
  final String ownerName;
  final bool isJoined;
  final int? userRole; // 1=Member, 2=Moderator, 3=Admin, 4=Owner
  final DateTime? createdAt;

  const CommunityEntity({
    required this.id,
    required this.name,
    required this.description,
    this.avatarUrl,
    this.bannerUrl,
    this.storyUrl,
    required this.categoryId,
    required this.category,
    required this.memberCount,
    required this.visibility,
    required this.ownerId,
    required this.ownerName,
    required this.isJoined,
    this.userRole,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        avatarUrl,
        bannerUrl,
        storyUrl,
        categoryId,
        category,
        memberCount,
        visibility,
        ownerId,
        ownerName,
        isJoined,
        userRole,
        createdAt,
      ];
}
