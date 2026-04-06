class NoteEntity {
  final String id;
  final String title;
  final String fileUrl;
  final String fileType;
  final String visibility;
  final String? description;
  final int likeCount;
  final int commentCount;
  final String? repositoryId;
  final String? repositoryName;
  final DateTime createdAt;
  final List<String> tags;

  const NoteEntity({
    required this.id,
    required this.title,
    required this.fileUrl,
    required this.fileType,
    required this.visibility,
    this.description,
    this.likeCount = 0,
    this.commentCount = 0,
    this.repositoryId,
    this.repositoryName,
    required this.createdAt,
    this.tags = const [],
  });
}
