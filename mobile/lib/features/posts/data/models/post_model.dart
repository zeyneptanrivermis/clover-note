import '../../domain/entities/post_entity.dart';

class PollOptionModel extends PollOptionEntity {
  const PollOptionModel({
    required super.id,
    required super.optionText,
    required super.voteCount,
    required super.percentage,
  });

  factory PollOptionModel.fromJson(Map<String, dynamic> json) => PollOptionModel(
        id: json['id']?.toString() ?? '',
        optionText: json['optionText'] as String? ?? '',
        voteCount: json['voteCount'] as int? ?? 0,
        percentage: (json['percentage'] as num?)?.toDouble() ?? 0.0,
      );

  PollOptionEntity toEntity() => PollOptionEntity(
        id: id,
        optionText: optionText,
        voteCount: voteCount,
        percentage: percentage,
      );
}

class PollModel extends PollEntity {
  const PollModel({
    required super.id,
    required super.question,
    required super.isMultipleChoice,
    super.endsAt,
    required super.totalVotes,
    required super.options,
    required super.myVotedOptionIds,
  });

  factory PollModel.fromJson(Map<String, dynamic> json) => PollModel(
        id: json['id']?.toString() ?? '',
        question: json['question'] as String? ?? '',
        isMultipleChoice: json['isMultipleChoice'] as bool? ?? false,
        endsAt: json['endsAt'] != null ? DateTime.tryParse(json['endsAt'].toString()) : null,
        totalVotes: json['totalVotes'] as int? ?? 0,
        options: (json['options'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PollOptionModel.fromJson)
            .toList(),
        myVotedOptionIds: (json['myVotedOptionIds'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
      );

  PollEntity toEntity() => PollEntity(
        id: id,
        question: question,
        isMultipleChoice: isMultipleChoice,
        endsAt: endsAt,
        totalVotes: totalVotes,
        options: options,
        myVotedOptionIds: myVotedOptionIds,
      );
}

class PostCommentModel extends PostCommentEntity {
  const PostCommentModel({
    required super.id,
    required super.postId,
    super.parentCommentId,
    required super.content,
    required super.createdAt,
    required super.likeCount,
    required super.isLikedByMe,
    required super.authorId,
    super.authorName,
    super.authorUsername,
    super.authorAvatarUrl,
    required super.replies,
  });

  factory PostCommentModel.fromJson(Map<String, dynamic> json) => PostCommentModel(
        id: json['id']?.toString() ?? '',
        postId: json['postId']?.toString() ?? '',
        parentCommentId: json['parentCommentId']?.toString(),
        content: json['content'] as String? ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        likeCount: json['likeCount'] as int? ?? 0,
        isLikedByMe: json['isLikedByMe'] as bool? ?? false,
        authorId: json['authorId']?.toString() ?? '',
        authorName: json['authorName'] as String?,
        authorUsername: json['authorUsername'] as String?,
        authorAvatarUrl: json['authorAvatarUrl'] as String?,
        replies: (json['replies'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(PostCommentModel.fromJson)
            .toList(),
      );

  PostCommentEntity toEntity() => PostCommentEntity(
        id: id,
        postId: postId,
        parentCommentId: parentCommentId,
        content: content,
        createdAt: createdAt,
        likeCount: likeCount,
        isLikedByMe: isLikedByMe,
        authorId: authorId,
        authorName: authorName,
        authorUsername: authorUsername,
        authorAvatarUrl: authorAvatarUrl,
        replies: replies,
      );
}

class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.title,
    super.content,
    super.imageUrl,
    required super.postType,
    required super.isPinned,
    required super.createdAt,
    required super.likeCount,
    required super.commentCount,
    required super.viewCount,
    required super.isLikedByMe,
    required super.authorId,
    super.authorName,
    super.authorUsername,
    super.authorAvatarUrl,
    super.communityId,
    super.communityName,
    super.linkedNoteId,
    super.linkedNoteTitle,
    super.poll,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) => PostModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] as String? ?? '',
        content: json['content'] as String?,
        imageUrl: json['imageUrl'] as String?,
        postType: json['postType'] as int? ?? 0,
        isPinned: json['isPinned'] as bool? ?? false,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
            : DateTime.now(),
        likeCount: json['likeCount'] as int? ?? 0,
        commentCount: json['commentCount'] as int? ?? 0,
        viewCount: json['viewCount'] as int? ?? 0,
        isLikedByMe: json['isLikedByMe'] as bool? ?? false,
        authorId: json['authorId']?.toString() ?? '',
        authorName: json['authorName'] as String?,
        authorUsername: json['authorUsername'] as String?,
        authorAvatarUrl: json['authorAvatarUrl'] as String?,
        communityId: json['communityId']?.toString(),
        communityName: json['communityName'] as String?,
        linkedNoteId: json['linkedNoteId']?.toString(),
        linkedNoteTitle: json['linkedNoteTitle'] as String?,
        poll: json['poll'] != null
            ? PollModel.fromJson(json['poll'] as Map<String, dynamic>)
            : null,
      );

  PostEntity toEntity() => PostEntity(
        id: id,
        title: title,
        content: content,
        imageUrl: imageUrl,
        postType: postType,
        isPinned: isPinned,
        createdAt: createdAt,
        likeCount: likeCount,
        commentCount: commentCount,
        viewCount: viewCount,
        isLikedByMe: isLikedByMe,
        authorId: authorId,
        authorName: authorName,
        authorUsername: authorUsername,
        authorAvatarUrl: authorAvatarUrl,
        communityId: communityId,
        communityName: communityName,
        linkedNoteId: linkedNoteId,
        linkedNoteTitle: linkedNoteTitle,
        poll: poll,
      );
}
