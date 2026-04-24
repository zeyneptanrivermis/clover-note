import 'package:equatable/equatable.dart';

class CommunityEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String? avatarUrl;
  final String? bannerUrl;
  final String? storyUrl;
  final String category;
  final int memberCount;
  final String visibility;
  final String ownerId;
  final String ownerName;
  final bool isJoined;

  const CommunityEntity({
    required this.id,
    required this.name,
    required this.description,
    this.avatarUrl,
    this.bannerUrl,
    this.storyUrl,
    required this.category,
    required this.memberCount,
    required this.visibility,
    required this.ownerId,
    required this.ownerName,
    required this.isJoined,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        avatarUrl,
        bannerUrl,
        storyUrl,
        category,
        memberCount,
        visibility,
        ownerId,
        ownerName,
        isJoined,
      ];
}
