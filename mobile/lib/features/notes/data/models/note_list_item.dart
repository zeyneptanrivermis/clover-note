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
  });

  factory NoteListItem.fromJson(Map<String, dynamic> json) {
    return NoteListItem(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] as String?,
      fileUrl: json['fileUrl'] ?? '',
      fileType: json['fileType'] ?? '',
      visibility: json['visibility'] is int 
          ? VisibilityType.fromInt(json['visibility'] as int)
          : VisibilityType.private,
      repositoryName: json['repositoryName'] as String?,
      universityName: json['universityName'] as String? ?? json['repositoryName'] as String?,
      creatorName: json['creatorName'] as String? ?? json['authorName'] as String?,
      creatorAvatarUrl: json['creatorAvatarUrl'] as String? ?? json['authorAvatarUrl'] as String?,
      isLiked: json['isLiked'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }
}
