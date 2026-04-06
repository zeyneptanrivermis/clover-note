import '../../domain/entities/note_entity.dart';

class NoteModel extends NoteEntity {
  const NoteModel({
    required super.id,
    required super.title,
    required super.fileUrl,
    required super.fileType,
    required super.visibility,
    super.description,
    super.likeCount = 0,
    super.commentCount = 0,
    super.repositoryId,
    super.repositoryName,
    required super.createdAt,
    super.tags,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      fileUrl: json['fileUrl'] as String? ?? '',
      fileType: json['fileType'] as String? ?? '',
      visibility: json['visibility']?.toString() ?? '',
      description: json['description'] as String?,
      likeCount: json['likeCount'] as int? ?? 0,
      commentCount: json['commentCount'] as int? ?? 0,
      repositoryId: json['repositoryId'] as String?,
      repositoryName: json['repositoryName'] as String?,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt'] as String) 
          : DateTime.now(),
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'fileUrl': fileUrl,
    'fileType': fileType,
    'visibility': visibility,
    'description': description,
    'likeCount': likeCount,
    'commentCount': commentCount,
    'repositoryId': repositoryId,
    'repositoryName': repositoryName,
    'createdAt': createdAt.toIso8601String(),
    'tags': tags,
  };

  NoteEntity toEntity() => NoteEntity(
    id: id,
    title: title,
    fileUrl: fileUrl,
    fileType: fileType,
    visibility: visibility,
    repositoryId: repositoryId,
    repositoryName: repositoryName,
    createdAt: createdAt,
    tags: tags,
  );
}
