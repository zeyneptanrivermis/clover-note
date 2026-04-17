class CommentModel {
  final String id;
  final String noteId;
  final String userId;
  final String userName;
  final String? userAvatarUrl;
  final String content;
  final DateTime created;
  final String? parentCommentId;

  CommentModel({
    required this.id,
    required this.noteId,
    required this.userId,
    required this.userName,
    this.userAvatarUrl,
    required this.content,
    required this.created,
    this.parentCommentId,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id']?.toString() ?? '',
      noteId: json['noteId']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      userName: json['userName'] as String? ?? '',
      userAvatarUrl: json['userAvatarUrl'] as String?,
      content: json['content'] as String? ?? '',
      created: json['created'] != null
          ? DateTime.tryParse(json['created'].toString()) ?? DateTime.now()
          : DateTime.now(),
      parentCommentId: json['parentCommentId']?.toString(),
    );
  }
}
