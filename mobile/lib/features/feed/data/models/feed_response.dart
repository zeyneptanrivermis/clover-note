import 'package:mobile/features/notes/data/models/note_list_item.dart';
import 'package:mobile/features/posts/data/models/post_model.dart';
import 'package:mobile/features/posts/domain/entities/post_entity.dart';

class FeedResponse {
  final List<NoteListItem> notes;
  final List<PostEntity> posts;
  final String? nextCursor;
  final int? totalCount;
  final int? page;
  final int? pageSize;

  FeedResponse({
    required this.notes,
    required this.posts,
    this.nextCursor,
    this.totalCount,
    this.page,
    this.pageSize,
  });

  factory FeedResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    
    return FeedResponse(
      notes: (data['items'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(NoteListItem.fromJson)
          .toList(),
      posts: (data['posts'] as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(PostModel.fromJson)
          .toList(),
      nextCursor: data['nextCursor'] as String?,
      totalCount: data['totalCount'] as int?,
      page: data['page'] as int?,
      pageSize: data['pageSize'] as int?,
    );
  }
}
