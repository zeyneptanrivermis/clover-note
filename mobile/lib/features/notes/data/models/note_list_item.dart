import 'package:mobile/core/enums/visibility_type.dart';

class NoteListItem {
  final String id;
  final String title;
  final String? description;
  final String fileUrl;
  final String fileType;
  final VisibilityType visibility;
  final String? repositoryName;
  final String? universityName;
  final String? creatorName;
  final String? creatorAvatarUrl;
  final DateTime createdAt;
  final List<String> tags;
  final bool isLiked;
  final int likeCount;
  final int commentCount;

  NoteListItem({
    required this.id,
    required this.title,
    this.description,
    required this.fileUrl,
    required this.fileType,
    required this.visibility,
    this.repositoryName,
    this.universityName,
    this.creatorName,
    this.creatorAvatarUrl,
    required this.createdAt,
    required this.tags,
    this.isLiked = false,
    this.likeCount = 0,
    this.commentCount = 0,
  });

  factory NoteListItem.fromJson(Map<String, dynamic> json) {
    return NoteListItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] as String?,
      fileUrl: json['fileUrl'] ?? '',
      fileType: json['fileType'] ?? '',
      visibility: _parseVisibility(json['visibility']),
      repositoryName: json['repositoryName'] as String?,
      universityName: json['universityName'] as String? ?? json['repositoryName'] as String?,
      creatorName: json['creatorName'] as String? ?? json['authorName'] as String?,
      creatorAvatarUrl: json['creatorAvatarUrl'] as String? ?? json['authorAvatarUrl'] as String?,
      isLiked: json['isLikedByMe'] as bool? ?? json['isLiked'] as bool? ?? false,
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  static VisibilityType _parseVisibility(dynamic value) {
    if (value is int) return VisibilityType.fromInt(value);
    if (value is String) {
      final str = value.toLowerCase();
      if (str.contains('public')) return VisibilityType.public;
      if (str.contains('followers')) return VisibilityType.followersOnly;
      if (str.contains('shared')) return VisibilityType.shared;
    }
    return VisibilityType.private;
  }
}
