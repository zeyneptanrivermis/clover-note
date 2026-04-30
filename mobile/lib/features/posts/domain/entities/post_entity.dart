class PollOptionEntity {
  final String id;
  final String optionText;
  final int voteCount;
  final double percentage;

  const PollOptionEntity({
    required this.id,
    required this.optionText,
    required this.voteCount,
    required this.percentage,
  });
}

class PollEntity {
  final String id;
  final String question;
  final bool isMultipleChoice;
  final DateTime? endsAt;
  final int totalVotes;
  final List<PollOptionEntity> options;
  final List<String> myVotedOptionIds;

  bool get isExpired => endsAt != null && endsAt!.isBefore(DateTime.now().toUtc());

  const PollEntity({
    required this.id,
    required this.question,
    required this.isMultipleChoice,
    this.endsAt,
    required this.totalVotes,
    required this.options,
    required this.myVotedOptionIds,
  });
}

class PostCommentEntity {
  final String id;
  final String postId;
  final String? parentCommentId;
  final String content;
  final DateTime createdAt;
  final int likeCount;
  final bool isLikedByMe;
  final String authorId;
  final String? authorName;
  final String? authorUsername;
  final String? authorAvatarUrl;
  final List<PostCommentEntity> replies;

  const PostCommentEntity({
    required this.id,
    required this.postId,
    this.parentCommentId,
    required this.content,
    required this.createdAt,
    required this.likeCount,
    required this.isLikedByMe,
    required this.authorId,
    this.authorName,
    this.authorUsername,
    this.authorAvatarUrl,
    required this.replies,
  });
}

class PostEntity {
  final String id;
  final String title;
  final String? content;
  final String? imageUrl;
  final int postType;
  final bool isPinned;
  final DateTime createdAt;
  final int likeCount;
  final int commentCount;
  final int viewCount;
  final bool isLikedByMe;
  final String authorId;
  final String? authorName;
  final String? authorUsername;
  final String? authorAvatarUrl;
  final String? communityId;
  final String? communityName;
  final String? linkedNoteId;
  final String? linkedNoteTitle;
  final PollEntity? poll;

  const PostEntity({
    required this.id,
    required this.title,
    this.content,
    this.imageUrl,
    required this.postType,
    required this.isPinned,
    required this.createdAt,
    required this.likeCount,
    required this.commentCount,
    required this.viewCount,
    required this.isLikedByMe,
    required this.authorId,
    this.authorName,
    this.authorUsername,
    this.authorAvatarUrl,
    this.communityId,
    this.communityName,
    this.linkedNoteId,
    this.linkedNoteTitle,
    this.poll,
  });
}
