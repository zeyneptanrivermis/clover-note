class CreatePollRequest {
  final String question;
  final bool isMultipleChoice;
  final DateTime? endsAt;
  final List<String> options;

  CreatePollRequest({
    required this.question,
    required this.isMultipleChoice,
    this.endsAt,
    required this.options,
  });

  Map<String, dynamic> toJson() => {
        'question': question,
        'isMultipleChoice': isMultipleChoice,
        if (endsAt != null) 'endsAt': endsAt!.toUtc().toIso8601String(),
        'options': options,
      };
}

class CreatePostRequest {
  final String title;
  final String? content;
  final String? linkedNoteId;
  final String? communityId;
  final int postType;
  final CreatePollRequest? poll;

  CreatePostRequest({
    required this.title,
    this.content,
    this.linkedNoteId,
    this.communityId,
    this.postType = 0,
    this.poll,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        if (content != null) 'content': content,
        if (linkedNoteId != null) 'linkedNoteId': linkedNoteId,
        if (communityId != null) 'communityId': communityId,
        'postType': postType,
        if (poll != null) 'poll': poll!.toJson(),
      };
}

class UpdatePostRequest {
  final String? title;
  final String? content;

  UpdatePostRequest({this.title, this.content});

  Map<String, dynamic> toJson() => {
        if (title != null) 'title': title,
        if (content != null) 'content': content,
      };
}

class UpdatePostParams {
  final String id;
  final UpdatePostRequest request;

  UpdatePostParams({required this.id, required this.request});
}

class GetPagedPostsParams {
  final String id;
  final int pageNumber;
  final int pageSize;

  GetPagedPostsParams({required this.id, this.pageNumber = 1, this.pageSize = 20});
}

class AddCommentParams {
  final String postId;
  final String content;
  final String? parentCommentId;

  AddCommentParams({required this.postId, required this.content, this.parentCommentId});
}

class VotePollParams {
  final String postId;
  final List<String> optionIds;

  VotePollParams({required this.postId, required this.optionIds});
}
